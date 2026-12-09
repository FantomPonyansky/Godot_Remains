"""Merge the fixed Begin and Surf room documents into one seamless Begin map.

Run from any directory (overwrites godot/assets/data/maps/rooms/rooms_begin.json):
    python tools/merge_begin_surf.py
Add --check to verify the checked-in output without writing it.
"""
from __future__ import annotations

import argparse
import copy
import json
from pathlib import Path

import build_begin_union

ROOT = Path(__file__).resolve().parents[1]
ROOMS = ROOT / "godot" / "assets" / "data" / "maps" / "rooms"
BEGIN_BASE_PATH = ROOMS / "rooms_begin_base.json"
BEGIN_PATH = ROOMS / "rooms_begin.json"
SURF_PATH = ROOMS / "rooms_surf.json"
SURF_OFFSET = (4, 1)
COLS, ROWS = 48, 25
SOURCE = "2021 Rooms/rooms_begin.xml + 2021 Rooms/rooms_surf.xml (tools/merge_begin_surf.py)"


def load(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def room(doc: dict, name: str) -> dict:
    return next(row for row in doc["rooms"] if row["name"] == name)


def address(row: dict) -> tuple[int, int, int]:
    return int(row["x"]), int(row["y"]), int(row.get("z", 0))


def acts(obj: dict):
    """Yield every script command in an object, including nested commands."""
    if obj.get("tag") == "s":
        yield obj
    for child in obj.get("kids", []):
        yield from acts(child)


def strip_begin_surf_travel(row: dict) -> int:
    """Keep the exit's original health check and passed; remove only its travel."""
    changed = 0

    def prune(node: dict) -> None:
        nonlocal changed
        for child in node.get("kids", []):
            attrs = child.get("attrs", {})
            if (child.get("tag") == "s" and attrs.get("act") == "gotoland"
                    and attrs.get("val") == "surf"):
                attrs["val"] = "begin"
                attrs["n"] = "1"
                attrs["opt1"] = "4"
                attrs["opt2"] = "2"
                changed += 1
            prune(child)

    for obj in row.get("objs", []):
        prune(obj)
    return changed


def set_cell(row: dict, x: int, y: int, token: str) -> None:
    cells = row["rows"][y].split(".")
    assert len(cells) == COLS
    cells[x] = token
    row["rows"][y] = ".".join(cells)


def open_seam(doc: dict) -> None:
    """A new arrival room aligns Begin's floor with the original upper tunnel.

    Surf's first room moves above the next Surface room, at (5,1).
    Its old cell (4,2) becomes the level connector at Begin rows 13..19.
    The upper tunnel's left end opens down into the connector, so there is
    no ladder, offset coordinate system, or altered original room geometry.
    """
    old_arrival = room(doc, "surf_room_0_1")
    occupied = {address(row): row["name"] for row in doc["rooms"]}
    assert occupied[(4, 2, 0)] == "surf_room_0_1"
    assert (5, 1, 0) not in occupied
    assert occupied[(5, 2, 0)] == "surf_room_1_1"
    connector = copy.deepcopy(old_arrival)
    connector["name"] = "surf_arrival_link"
    connector["src_x"], connector["src_y"] = 0, 1
    connector["objs"] = []
    old_arrival["x"], old_arrival["y"] = 5, 1
    # A concrete ceiling over the connector; open the upper tunnel's left
    # end down into it. Drop 400 px, or walk left back into the Stable.
    for y in range(0, 13):
        for x in range(48):
            set_cell(connector, x, y, "_C")
    for y in range(13, 20):
        for x in range(48):
            set_cell(connector, x, y, "_")
    for y in range(20, 25):
        for x in range(48):
            set_cell(connector, x, y, "G")
    for x in range(48):
        set_cell(connector, 47, 12, "_")
    for y in range(13, 22):
        for x in range(48):
            set_cell(old_arrival, x, y, "_")
    for x in range(48):
        set_cell(old_arrival, x, 22, "G")
    doc["rooms"].append(connector)


def validate(doc: dict) -> None:
    rows = doc["rooms"]
    assert len(rows) == 41, len(rows)
    occupied = {}
    for row in rows:
        assert len(row["rows"]) == ROWS, row["name"]
        assert all(len(line.split(".")) == COLS for line in row["rows"]), row["name"]
        key = address(row)
        assert key not in occupied, (occupied.get(key), row["name"], key)
        occupied[key] = row["name"]
    names = [row["name"] for row in rows]
    assert len(set(names)) == len(names)
    assert occupied[(3, 2, 0)] == "room_3_2"
    assert occupied[(4, 2, 0)] == "surf_arrival_link"
    assert occupied[(5, 1, 0)] == "surf_room_0_1"
    assert occupied[(5, 2, 0)] == "surf_room_1_1"
    assert sum(name.startswith("surf_") for name in names) == 21
    arrival = room(doc, "surf_room_0_1")
    connector = room(doc, "surf_arrival_link")
    exit_room = room(doc, "room_3_2")
    for y in range(13, 20):
        assert connector["rows"][y].split(".")[0] == "_"
        assert exit_room["rows"][y].split(".")[-1] == "_"
        assert arrival["rows"][y].split(".")[0].startswith("_")
    for y in range(3, 10):
        assert arrival["rows"][y].split(".")[0].startswith("_")
    assert connector["rows"][12].split(".")[47] == "_"
    for y in range(13, 22):
        assert arrival["rows"][y].split(".")[0] == "_"
    for y in range(10, 22):
        assert arrival["rows"][y].split(".")[47] == "_"
    travels = [(row["name"], cmd["attrs"])
               for row in rows for obj in row.get("objs", []) for cmd in acts(obj)
               if cmd.get("attrs", {}).get("act") == "gotoland"
               and cmd.get("attrs", {}).get("val") in ("begin", "surf")
               and cmd.get("attrs", {}).get("n") != "1"]
    assert not travels, travels


def merged() -> dict:
    begin = load(BEGIN_BASE_PATH)
    surf = load(SURF_PATH)
    # Surf's Lands.xml defaults become room-local options in the union. They
    # are explicit here so this tool does not depend on concurrently edited
    # runtime registry data.
    surf_options = {"backwall": "sky", "fon": "fonDarkClouds", "color": "blue",
                    "vis": "10", "music": "music_surf"}
    original_begin = [copy.deepcopy(row) for row in begin["rooms"]
                      if not str(row["name"]).startswith("surf_")]
    assert len(original_begin) == 20
    out = copy.deepcopy(begin)
    out["source"] = SOURCE
    out["rooms"] = original_begin
    assert strip_begin_surf_travel(room(out, "room_3_2")) == 1
    for source in surf["rooms"]:
        row = copy.deepcopy(source)
        old_x, old_y, _ = address(row)
        row["name"] = "surf_" + str(source["name"])
        row["x"], row["y"] = old_x + SURF_OFFSET[0], old_y + SURF_OFFSET[1]
        # Original addresses are needed to migrate saves made in the separate Surf land.
        row["src_x"], row["src_y"] = old_x, old_y
        # Surf's Lands.xml defaults become room-local options in the union.
        row["options"] = dict(surf_options, **row.get("options", {}))
        out["rooms"].append(row)
    open_seam(out)
    validate(out)
    return out


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="validate output without writing")
    args = parser.parse_args()
    doc = merged()
    # Stable, readable output; no dependence on dictionary/set iteration order.
    text = json.dumps(doc, ensure_ascii=False, separators=(",", ":")) + "\n"
    if args.check:
        assert load(BEGIN_PATH) == doc, "rooms_begin.json is stale; run tools/merge_begin_surf.py"
    else:
        BEGIN_PATH.write_text(text, encoding="utf-8")
    validate(load(BEGIN_PATH))
    build_begin_union.build(doc)
    print("rooms_begin.json: 41 rooms; Surf offset +4,+1; seam begin(3,2) <-> arrival link(4,2) <-> surf(5,1)")


if __name__ == "__main__":
    main()
