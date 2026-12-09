extends SceneTree

## Synthetic v2 surf snapshot: exact room/cell keys, folded band memory, ghosts.
## godot --headless --path godot -s res://tests/test_begin_surf_migration.gd

const Migration := preload("res://scripts/map/begin_surf_migration.gd")
const RoomFile := preload("res://scripts/map/room_file.gd")

var _bad := false


func _init() -> void:
	RoomFile.prime("rooms_begin", {"rooms": [{
		"name": "arrival", "x": 5, "y": 1, "src_x": 0, "src_y": 1,
	}, {
		"name": "lower", "x": 5, "y": 3, "src_x": 1, "src_y": 2,
	}]})
	RoomFile.prime("rooms_surf", {"rooms": [{
		"name": "probe", "x": 1, "y": 2,
		"rows": _blank_rows(),
		"objs": [
			{"id": "woodbox", "x": 4, "y": 8},
			{"id": "septum", "x": 7, "y": 10},
		],
	}]})
	var old := {
		"version": 2, "land": "surf", "pos": [60.0, 1511.0], "room": [60.0, 1511.0],
		"lands": {
			"begin": {"flags": {"keep": true}, "doors": {"door:3,1:4,10": {"open": true}}, "fog": {"0:0:0:1": [9]}},
			"surf": {
				"ents": {"door|septum||[1, 2]|(1960, 2111)": {"pos": [1960.0, 2111.0]}},
				"extra": {"door|septum||[1, 2]|(1960, 2111)": {"uid": "probe"}},
				"doors": {"septum_0": {"open": true}},
				"broken": ["1,2"],
				"fog": {"0:1:2:0": [1, 2]},
				"fog_mem": {"0:1:2:0": [3]},
				"xp_left": {"1,2": 2},
				"drops": [{"pos": [1960.0, 2111.0]}],
				"ghosts": [{"probe": [1960.0, 2111.0], "parts": [{"xf": [1.0, 0.0, 0.0, 1.0, 1960.0, 2111.0]}]}],
				"flags": {"enspawn|1,2": 1, "test_1960_2111": true},
			},
		},
	}
	var got := Migration.apply(old)
	_eq(str(got.land), "begin", "active land")
	_eq(got.pos, [9660.0, 1511.0], "active position in relocated arrival")
	_eq(got.room, [9660.0, 1511.0], "active room in relocated arrival")
	if got.lands.has("surf"):
		_fail("surf left")
	var land: Dictionary = got.lands.get("begin", {})
	var wid := "door|septum||[5, 3]|(9640.0, 3111.0)"
	if not land.get("ents", {}).has(wid) or not land.get("extra", {}).has(wid):
		_fail("entity identity")
	else:
		_eq(land.ents[wid].pos, [9640.0, 3111.0], "entity position")
	_eq(land.get("doors", {}).get("septum:5,3:7,10", {}).get("open", false), true, "legacy door")
	_eq(land.get("doors", {}).get("door:3,1:4,10", {}).get("open", false), true, "existing door")
	_eq(land.get("broken", []), ["5,3"], "broken address")
	_eq(land.get("fog", {}).get("0:5:3:0", []), [1, 2], "fog address")
	_eq(land.get("fog", {}).get("0:4:1:1", []), [9], "begin fog address")
	_eq(land.get("fog_mem", {}).get("0:5:3:0", []), [3], "fog memory")
	_eq(land.get("xp_left", {}).get("5,3", 0), 2, "XP address")
	_eq(land.get("drops", [])[0].pos, [9640.0, 3111.0], "drop")
	var ghost: Dictionary = land.get("ghosts", [])[0]
	_eq(ghost.probe, [9640.0, 3111.0], "ghost probe")
	_eq(ghost.parts[0].xf, [1.0, 0.0, 0.0, 1.0, 9640.0, 3111.0], "ghost transform")
	_eq(land.get("flags", {}).get("enspawn|5,3", 0), 1, "spawn flag")
	_eq(land.get("flags", {}).get("test_9640_3111", false), true, "world flag")
	_eq(land.get("flags", {}).get("keep", false), true, "existing flag")
	_eq(str(Migration.apply(got).land), "begin", "idempotent")
	if not _bad:
		print("BEGIN_SURF_MIGRATION_OK")
	RoomFile.drop_cache()
	quit(1 if _bad else 0)


func _blank_rows() -> Array:
	var out: Array = []
	var row: Array = []
	for x in 48:
		row.append("_")
	for y in 25:
		out.append(".".join(row))
	return out


func _eq(got: Variant, want: Variant, label: String) -> void:
	if got != want:
		_fail("%s: got %s want %s" % [label, got, want])


func _fail(label: String) -> void:
	_bad = true
	push_error("begin/surf migration: " + label)
