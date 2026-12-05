class_name RoomFlags
extends RefCounted

## Location room options (Location.buildLoc over LandAct defaults), one row per
## room of the active land, keyed by its layout cell. Built on first use from
## the land's bound rooms. Queries take a world point; without one they use
## the player's.
##
## allows(flag): levit (levitoff), port (portoff), destroy (desoff), pet
## (petoff), black (noblack), map (nomap), and the base bans weapons, tele,
## containers (Location.base: no weapons, telekinesis or opening containers).

const TILE := 40.0
const COLS := 48
const ROWS := 25
const META := "room_env"
const META_GRAV := "tile_grav"
const META_OP := "tile_op"
const _Registry := preload("res://scripts/map/land_registry.gd")
const _Grid := preload("res://scripts/map/room_grid.gd")
const _Addr := preload("res://scripts/map/room_address.gd")

## ColorFilter.ColorTable.
const COLORS := {
	"green": Color(0.80, 1.16, 0.80),
	"red": Color(1.10, 0.90, 0.70),
	"fire": Color(1.10, 0.70, 0.50),
	"lab": Color(0.90, 1.10, 0.70),
	"black": Color(0.50, 0.70, 0.60),
	"blue": Color(0.80, 0.80, 1.16),
	"sky": Color(0.85, 1.12, 1.12),
	"yellow": Color(1.25, 1.20, 0.90),
	"purple": Color(1.08, 0.80, 1.12),
	"pink": Color(1.10, 0.90, 1.00),
	"blood": Color(1.08, 0.60, 1.08),
	"blood2": Color(1.00, 0.10, 0.10),
	"dark": Color(0.00, 0.00, 0.00),
	"mf": Color(0.50, 0.50, 1.08),
}
const BASE_BANS := ["weapons", "tele", "containers"]


## Room env rows of land: {Vector2i layout cell: row}.
static func envs(land: Node) -> Dictionary:
	if land == null:
		return {}
	if land.has_meta(META):
		return land.get_meta(META)
	var out := {}
	var id := str(land.get("land_id")) if land.get("land_id") != null else ""
	if id == "":
		id = "begin"
	var act: Dictionary = _Registry.land(id).get("options", {})
	for room_v in _rooms_of(land):
		var room: Dictionary = room_v
		out[Vector2i(int(room.get("x", 0)), int(room.get("y", 0)))] = row_of(room, act, id)
	land.set_meta(META, out)
	return out


## Location fields for one room dictionary (options, water) over the land's options.
static func row_of(room: Dictionary, act: Dictionary, land_id: String) -> Dictionary:
	var o: Dictionary = room.get("options", {})
	var home := land_id == "stable_pi"
	var atk := land_id == "stable_pi_atk"
	var water := 100
	if room.has("water"):
		water = int(room.water)
	elif o.has("wlevel"):
		water = _Registry.int_of(o.wlevel, 100)
	var color := str(o.get("color", act.get("color", "")))
	if home:
		color = "yellow"
	elif atk:
		color = "fire"
	return {
		"base": o.has("base") or home,
		"train": o.has("train"),
		"bezdna": o.has("bezdna"),
		# Land.buildLand: the second (z = 1) layer of a cell never has a map.
		"map": not o.has("nomap") and int(room.get("z", 0)) == 0,
		"levit": not o.has("levitoff"),
		"port": not o.has("portoff"),
		"destroy": not o.has("desoff"),
		"pet": not o.has("petoff"),
		"black": not o.has("noblack"),
		"rad": _num(o, act, "rad", 0.0),
		"wrad": _num(o, act, "wrad", 1.0),
		"wdam": _num(o, act, "wdam", 0.0),
		"wtipdam": _dam_type(str(o.get("wtipdam", act.get("wtipdam", "venom")))),
		"wtip": int(_num(o, act, "wtip", 0.0)),
		"wopac": _num(o, act, "wopac", 0.0),
		"water": water,
		_Grid.WATER: _Grid.build_water(room.get("rows", []), water),
		_Grid.GAS: _Grid.room_gas(_num(o, act, "rad", 0.0)),
		"rows": room.get("rows", []),
		"color": color,
		"dark": int(_Registry.float_of(o.get("dark", act.get("darkness", 0)), 0.0)),
		"backform": _Registry.int_of(o.get("backform"), 0),
	}


static func _num(o: Dictionary, act: Dictionary, key: String, fallback: float) -> float:
	if o.has(key):
		return _Registry.float_of(o[key], fallback)
	if act.has(key):
		return _Registry.float_of(act[key], fallback)
	return fallback


## Resistances.parseDamageType for the names rooms use.
static func _dam_type(raw: String) -> String:
	var key := raw.strip_edges().to_lower()
	if key.begins_with("dam_"):
		return key.to_upper()
	if key.is_valid_int():
		return "DAM_VENOM"
	return "DAM_" + key.to_upper() if key != "" else "DAM_VENOM"


static func _rooms_of(land: Node) -> Array:
	var actors := land.get_node_or_null("Actors")
	if actors:
		var bound: Variant = actors.get("_bound_rooms")
		if bound is Array and not (bound as Array).is_empty():
			return bound
	var fog := land.get_tree().get_first_node_in_group("fog") if land.is_inside_tree() else null
	if fog and fog.has_method("begin_rooms"):
		return fog.begin_rooms()
	return []


static func cell_of(at: Vector2) -> Vector2i:
	return Vector2i(floori(at.x / (COLS * TILE)), floori(at.y / (ROWS * TILE)))


## A shared room border is ordinary tile, not the outer shell of the land.
## Back and trial rooms are standalone locations: all their edges stay hard.
static func map_edge(at: Vector2, land: Node = null) -> bool:
	if land == null:
		land = active_land()
	if land == null or not land.has_meta(_Addr.META_AT):
		return true
	var room := cell_of(at)
	var cell := Vector2i(floori(at.x / TILE), floori(at.y / TILE))
	var cx := cell.x - room.x * COLS
	var cy := cell.y - room.y * ROWS
	if cx != 0 and cx != COLS - 1 and cy != 0 and cy != ROWS - 1:
		return false
	var layer := _Addr.layer_at(land, room)
	if layer != _Addr.MAIN and layer != _Addr.SKY:
		return true
	if _Addr.at(land, room).is_empty():
		return true
	for dir_v in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var dir: Vector2i = dir_v
		if (dir.x < 0 and cx != 0) or (dir.x > 0 and cx != COLS - 1) or (dir.y < 0 and cy != 0) or (dir.y > 0 and cy != ROWS - 1):
			continue
		if _Addr.at(land, room + dir).is_empty():
			return true
	return false


static func active_land() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	# editor_validate loads this script with -s, which has no autoloads.
	var run := tree.root.get_node_or_null("/root/Run")
	if run != null:
		return run.call("land") as Node
	return tree.get_first_node_in_group("active_land")


static func player_pos() -> Vector2:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return Vector2.INF
	var run := tree.root.get_node_or_null("/root/Run")
	var player: Node2D = null
	if run != null:
		player = run.call("local_player") as Node2D
	else:
		player = tree.get_first_node_in_group("player") as Node2D
	return player.global_position if player else Vector2.INF


## The room row at a world point of the active land ({} outside every room).
static func env_at(at: Variant = null, land: Node = null) -> Dictionary:
	var point: Vector2 = player_pos() if at == null else at
	if land == null:
		land = active_land()
	if land == null or point == Vector2.INF:
		return {}
	return envs(land).get(cell_of(point), {})


## RoomFlags.allows("pet") and friends. Rooms without a row allow everything.
static func allows(flag: String, at: Variant = null) -> bool:
	var env := env_at(at)
	if env.is_empty():
		return true
	if flag in BASE_BANS:
		return not bool(env.get("base", false))
	return bool(env.get(flag, true))


## Tile.water at a world point of the active land.
static func water_at(point: Vector2) -> bool:
	var env := env_at(point)
	if not _Grid.has_water(env):
		return false
	var i := floori(point.x / TILE) - cell_of(point).x * COLS
	var j := floori(point.y / TILE) - cell_of(point).y * ROWS
	return _Grid.wet(env, i, j)


## World y of the water surface in the point's tile column: the top of the
## water run holding the point, else of the first one below it; INF without.
static func water_y(at: Variant = null) -> float:
	var point: Vector2 = player_pos() if at == null else at
	var env := env_at(point)
	if not _Grid.has_water(env):
		return INF
	var cell := cell_of(point)
	var i := clampi(floori(point.x / TILE) - cell.x * COLS, 0, COLS - 1)
	var j := clampi(floori(point.y / TILE) - cell.y * ROWS, 0, ROWS - 1)
	if not _Grid.wet(env, i, j):
		while j < ROWS and not _Grid.wet(env, i, j):
			j += 1
		if j >= ROWS:
			return INF
	while j > 0 and _Grid.wet(env, i, j - 1):
		j -= 1
	return float(cell.y * ROWS + j) * TILE


static func in_water(point: Vector2) -> bool:
	return water_at(point)


## Tile_Definition.hidingSpot: a backWall overlay O (wall_machinery) or S (wall_pipes)
## after the tile's opening block (TileRegistry.decode).
static func hiding_at(point: Vector2) -> bool:
	var env := env_at(point)
	var rows: Array = env.get("rows", [])
	if rows.is_empty():
		return false
	var i := floori(point.x / TILE) - cell_of(point).x * COLS
	var j := floori(point.y / TILE) - cell_of(point).y * ROWS
	if j < 0 or j >= rows.size():
		return false
	var parts := str(rows[j]).split(".")
	if i < 0 or i >= parts.size():
		return false
	var code := parts[i]
	return code.find("O", 1) > 0 or code.find("S", 1) > 0


## Tile.gravity: Area grav lifts (setLift) by tile, 1 elsewhere.
static func gravity_at(point: Vector2, land: Node = null) -> float:
	if land == null:
		land = active_land()
	if land == null or not land.has_meta(META_GRAV):
		return 1.0
	var cells: Dictionary = land.get_meta(META_GRAV)
	if cells.is_empty():
		return 1.0
	return float(cells.get(Vector2i(floori(point.x / TILE), floori(point.y / TILE)), 1.0))


static func set_gravity(land: Node, cells: Array, value: float) -> void:
	if land == null:
		return
	var map: Dictionary = land.get_meta(META_GRAV) if land.has_meta(META_GRAV) else {}
	for c in cells:
		if is_equal_approx(value, 1.0):
			map.erase(c)
		else:
			map[c] = value
	land.set_meta(META_GRAV, map)


## Area tileop: the opacity of air tiles (Vector2i tile cells) for the fog.
static func set_air_opacity(land: Node, cells: Array, value: float) -> void:
	if land == null:
		return
	var map: Dictionary = land.get_meta(META_OP) if land.has_meta(META_OP) else {}
	for c in cells:
		map[c] = value
	land.set_meta(META_OP, map)
	if land.is_inside_tree():
		land.get_tree().call_group("fog", "air_opacity_changed", land)


