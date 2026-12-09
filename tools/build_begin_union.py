"""Build the wake-up scene's geometry and visual rooms from merged rooms_begin.

Called by tools/merge_begin_surf.py; also safe to run directly after that merge.
The training trigger and its actor data remain the existing hand-authored files.
"""
from __future__ import annotations

import json
from pathlib import Path

import extract_begin as extract

ROOT = Path(__file__).resolve().parents[1]
MAPS = ROOT / "godot" / "assets" / "data" / "maps"
ROOMS = MAPS / "rooms" / "rooms_begin.json"


def build(doc: dict | None = None) -> None:
    doc = doc or json.loads(ROOMS.read_text(encoding="utf-8"))
    blocks, overlays = extract.load_pieces()
    obj_defs = extract.load_objs()
    solid_cells = {}
    platform_cells = {}
    slope_cells = []
    ladder_cells = {}
    door_cells = set()
    doors = []
    spawns = []
    rooms_out = []
    visual_rooms = []
    for room in doc["rooms"]:
        rx, ry, rz = int(room["x"]), int(room["y"]), int(room.get("z", 0))
        grid = []
        for j, row in enumerate(room["rows"]):
            decoded_row = []
            for i, code in enumerate(row.split(".")):
                state = extract.decode(code, blocks, overlays)
                decoded_row.append(state)
                if rz != 0:
                    continue
                wx, wy = rx * extract.ROOM_X + i, ry * extract.ROOM_Y + j
                if state["slope"]:
                    slope_cells.append({"x": wx, "y": wy, "side": state["slope"],
                                        "height": state["height"], "code": state["block"] or code})
                if state["ladder"]:
                    ladder_cells[(wx, wy)] = state["ladder"]
                if state["collision"] > 0 and not state["slope"]:
                    solid_cells[(wx, wy)] = (state["height"], state["block"] or code[:1],
                                             state["texture"], state["name"])
                elif state["platform"] and state["collision"] == 0 and not state["slope"]:
                    platform_cells[(wx, wy)] = (state["height"], state["texture"] or "platform")
            grid.append(decoded_row)
        if rz == 0:
            for j, row in enumerate(grid):
                for i, state in enumerate(row):
                    if not state["ladder"] or state["collision"] != 0 or state["platform"]:
                        continue
                    above = grid[j - 1][i]["ladder"] if j > 0 else ""
                    if above != state["ladder"]:
                        platform_cells[(rx * extract.ROOM_X + i, ry * extract.ROOM_Y + j)] = (4, "ladder_top")
        for obj in room.get("objs", []):
            oid = obj.get("id", "")
            ox, oy = int(obj.get("x", 0)), int(obj.get("y", 0))
            defin = obj_defs.get(oid, {})
            tip = defin.get("tip", "")
            if rz != 0:
                continue
            if tip == "spawnpoint":
                spawns.append({"room": [rx, ry], "cell": [ox, oy], "id": oid})
            elif tip == "door" or defin.get("door", 0) > 0:
                attrs = obj.get("attrs", {})
                size = int(attrs.get("w") or defin.get("size") or 1)
                wid = int(attrs.get("h") or defin.get("wid") or 1)
                for dx in range(size):
                    for dy in range(wid):
                        door_cells.add((rx * extract.ROOM_X + ox + dx, ry * extract.ROOM_Y + oy + dy))
                doors.append({"id": oid, "uid": attrs.get("uid", ""), "room": [rx, ry],
                              "cell": [ox, oy], "w": size, "h": wid, "phis": defin.get("phis", 1),
                              "opac": defin.get("opac", 1.0), "inter": defin.get("inter", False),
                              "open": attrs.get("open") == "1",
                              "px": (rx * extract.ROOM_X + ox) * extract.TILE,
                              "py": (ry * extract.ROOM_Y + oy) * extract.TILE})
        rooms_out.append({"name": room["name"], "x": rx, "y": ry, "z": rz, "rows": len(room["rows"])})
        visual_rooms.append({"name": room["name"], "x": rx, "y": ry, "z": rz,
                             "backwall": room.get("options", {}).get("backwall", "tBackWall"),
                             "rows": room["rows"]})
    for pos in door_cells:
        solid_cells.pop(pos, None)
        platform_cells.pop(pos, None)
    solid_rects = []
    for group, vertical in (({p: v for p, v in solid_cells.items() if v[0] == 4}, True),
                            ({p: v for p, v in solid_cells.items() if v[0] != 4}, False)):
        for x, y, w, h, key in extract.mesh(group, lambda p: p, vertical):
            height, code, texture, name = key
            top = (4 - height) * (extract.TILE // 4)
            solid_rects.append({"x": x * extract.TILE, "y": y * extract.TILE + top,
                                "w": w * extract.TILE, "h": h * extract.TILE - top,
                                "code": code, "texture": texture, "name": name})
    plat_rects = []
    for x, y, w, h, key in extract.mesh(platform_cells, lambda p: p, False):
        height, texture = key
        top = (4 - height) * (extract.TILE // 4)
        plat_rects.append({"x": x * extract.TILE, "y": y * extract.TILE + top,
                           "w": w * extract.TILE, "h": max(8, height * (extract.TILE // 4)),
                           "texture": texture})
    ladder_rects = [{"x": x * extract.TILE, "y": y * extract.TILE, "w": w * extract.TILE,
                     "h": h * extract.TILE, "side": side}
                    for x, y, w, h, side in extract.mesh(ladder_cells, lambda s: s, True)]
    slopes = [{"x": c["x"] * extract.TILE, "y": c["y"] * extract.TILE,
               "top": (4 - c["height"]) * (extract.TILE // 4),
               "side": c["side"], "code": c["code"]}
              for c in slope_cells if (c["x"], c["y"]) not in door_cells]
    start = next((s for s in spawns if s["room"] == [0, 0]), None)
    cell = start["cell"] if start else [3, 3]
    spawn_px = [(cell[0] + 1) * extract.TILE, (cell[1] + 1) * extract.TILE - 1]
    main = [r for r in rooms_out if r["z"] == 0]
    map_px = [(max(r["x"] for r in main) + 1) * extract.ROOM_X * extract.TILE,
              (max(r["y"] for r in main) + 1) * extract.ROOM_Y * extract.TILE]
    payload = {"id": "begin", "source": "rooms_begin.json (Begin + Surf union)",
               "symbol": "rooms_begin", "tile_px": extract.TILE,
               "room_tiles": [extract.ROOM_X, extract.ROOM_Y],
               "origin": "room x,y tile i,j -> pixel ((x*48+i)*40, (y*25+j)*40). Y grows downward.",
               "map_px": map_px, "spawn": {"px": spawn_px, "candidates": [start] if start else []},
               "rooms": rooms_out, "solids": solid_rects, "platforms": plat_rects,
               "ladders": ladder_rects, "slopes": slopes, "doors": doors}
    (MAPS / "begin_land.json").write_text(json.dumps(payload, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    visual = {"default_backwall": "tBackWall", "rooms": visual_rooms}
    (MAPS / "begin_visual.json").write_text(json.dumps(visual, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(f"begin_land.json / begin_visual.json: {len(rooms_out)} rooms, {len(doors)} doors, map {map_px}")


if __name__ == "__main__":
    build()
