extends RefCounted

## What a land remembers between visits and saves, for one land_props. Rows
## of the land plan are named by what they are and where they were placed
## (a wid). Units keep hp and position (so a unit that walked into another
## room comes back there), bodies stay where they fell, containers stay
## opened or unlocked, taken bonuses and dead units stay gone. Doors, broken
## wall cells, dropped items, trigger areas, the land's flags and fog
## exploration come back too. The stable (begin_actors.json) names its rows by
## list and index instead.

const _PS := preload("res://scripts/prop_state.gd")
const _Bounds := preload("res://scripts/map/room_bounds.gd")
const _Drop := preload("res://scripts/ground_loot.gd")
const _DoorArt := preload("res://scripts/door_art.gd")
const _FogSight := preload("res://scripts/fog_sight.gd")
const _ObjArt := preload("res://scripts/map/obj_art.gd")
const _UNIT_SCENE := "res://scenes/enemy.tscn"
## Unit metas a runtime unit is made again with.
const _UNIT_METAS := ["unit_id", "level", "hero", "tr", "vortex_minion", "ai_tip", "noagro", "hidden", "pole", "eid"]

const VERSION := 1
const TILE := 40.0
const ROOM_W := 1920.0
const ROOM_H := 1000.0

var props: Node2D
var land_id := ""
var bounds: Node2D
var _saved := {}
var _ents := {}
var _nodes := {}
var _broken := {}
var _flags := {}
var _names := {}
## Units made at run time (summons, reinforcements): wid -> how to make them again.
var _extra := {}
var _extra_n := 0
## Wids remembered as fog ghosts in the save; the real node starts hidden.
var _hidden := {}
## Plan rows by wid, so an unloaded room's rows can be spawned again.
var _rows := {}
## Wids whose room is unloaded (unload_room): their record is in _ents.
var _parked := {}
## Drop snapshots of unloaded rooms, by room key "x,y".
var _parked_drops := {}


func _init(owner: Node2D) -> void:
	props = owner


func land() -> Node:
	return props.get_parent()


## land_props._ready, before anything is spawned.
func begin(rooms: Array) -> void:
	var host := land()
	var value: Variant = host.get("land_id") if host else null
	land_id = str(value) if value != null and str(value) != "" else "begin"
	var ws := _ws()
	_load(ws.adopt(land_id, host) if ws else {})
	bounds = _Bounds.new()
	bounds.setup(props, rooms)
	props.add_child(bounds)
	_restore_fog()
	_restore_drops()
	_restore_extra()
	var scene := host.get_parent() if host else null
	if scene and not scene.child_entered_tree.is_connected(_on_scene_child):
		scene.child_entered_tree.connect(_on_scene_child)


func _load(snapshot: Dictionary) -> void:
	_saved = snapshot
	_ents = (snapshot.get("ents", {}) as Dictionary).duplicate(true)
	_extra = (snapshot.get("extra", {}) as Dictionary).duplicate(true)
	_flags = (snapshot.get("flags", {}) as Dictionary).duplicate(true)
	for key in _flags:
		var value: Variant = _flags[key]
		# JSON gives every number back as a float.
		if value is float and value == floorf(value) and absf(value) < 1e15:
			_flags[key] = int(value)
	_broken.clear()
	for key in snapshot.get("broken", []):
		_broken[str(key)] = true
	_parked.clear()
	_parked_drops.clear()


## After the doors are bound and the wooden walls shut.
func after_doors() -> void:
	var root := land().get_node_or_null("Doors")
	var saved: Dictionary = _saved.get("doors", {})
	if root and not saved.is_empty():
		for body in root.get_children():
			var door_key: String = str(body.get_meta("land_door_key")) if body.has_meta("land_door_key") else str(body.get("name"))
			var rec: Variant = saved.get(door_key, saved.get(str(body.name)))
			if rec is Dictionary:
				_restore_door(body, rec)
	_restore_broken()


func _restore_door(body: Node, rec: Dictionary) -> void:
	if rec.has("sign"):
		props.get("_signs").set_sign(body, int(rec.sign))
	if body.has_method("restore"):
		body.restore(rec)
		return
	if bool(rec.get("dead", false)):
		_DoorArt.break_open(body)
		var stand_in := body.get_node_or_null("StandIn") as CanvasItem
		if stand_in:
			stand_in.visible = false
		return
	if rec.has("lock"):
		_PS.put(body, "lock", float(rec.lock))
	if rec.has("hp"):
		_PS.put(body, "hp", int(rec.hp))
	if bool(rec.get("open", false)) != bool(_PS.getv(body, "door_open", false)):
		props.call("_apply_door", body, bool(rec.get("open", false)))


## Plan rows are queued: the bonus count per room comes back as it was left.
func after_plan() -> void:
	if _saved.has("xp_left"):
		props.set("_xp_left", (_saved.xp_left as Dictionary).duplicate())


## Names the row and returns the pending room key it spawns with: the room a
## remembered unit or box is in now, else the room it was placed in.
func queue_key(row: Dictionary) -> String:
	var feet: Variant = row.get("feet", row.get("rect", ""))
	var base := "%s|%s|%s|%s|%s" % [str(row.get("cat", "")), str(row.get("id", "")), str(row.get("unit_id", "")), str(row.get("room", "")), str(feet)]
	# Rows of a chained chunk (R5.6) are named apart from chunk 0's.
	if int(row.get("chunk", 0)) > 0:
		base = "c%d|%s" % [int(row.chunk), base]
	var n := int(_names.get(base, 0))
	_names[base] = n + 1
	var wid := base if n == 0 else "%s#%d" % [base, n]
	row["wid"] = wid
	_rows[wid] = row
	var room: Array = row.get("room", [0, 0])
	var rec: Variant = _ents.get(wid)
	if rec is Dictionary and (rec as Dictionary).has("pos"):
		var pos: Array = rec.pos
		return "%d,%d" % [floori(float(pos[0]) / ROOM_W), floori(float(pos[1]) / ROOM_H)]
	return "%d,%d" % [int(room[0]), int(room[1])]


## True when the row is remembered as gone and is not spawned.
func skips(row: Dictionary) -> bool:
	var rec: Variant = _ents.get(str(row.get("wid", "")))
	return rec is Dictionary and bool((rec as Dictionary).get("gone", false))


## After _spawn_row: the row's first new child carries its wid.
func spawned(row: Dictionary, before: int) -> void:
	var wid := str(row.get("wid", ""))
	if wid == "" or props.get_child_count() <= before:
		return
	_adopt_node(wid, props.get_child(before))


## The stable: children from index before were spawned from list prefix, in order.
func stamp_span(prefix: String, before: int) -> void:
	var k := 0
	for i in range(before, props.get_child_count()):
		var node := props.get_child(i)
		if node == bounds or node is _Drop:
			continue
		_adopt_node("%s%d" % [prefix, k], node)
		k += 1


func _adopt_node(wid: String, node: Node) -> void:
	node.set_meta("wid", wid)
	_nodes[wid] = node
	var rec: Variant = _ents.get(wid)
	if rec is Dictionary:
		_apply(node, rec)
	if _hidden.has(wid):
		_FogSight.hide_restored(node)


## A unit made at run time on this land's scene joins the land, so it is
## saved, frozen and carried with the land like the planned ones.
func _on_scene_child(node: Node) -> void:
	if node is CharacterBody2D and node.has_method("is_alert") and not node.has_meta("wid"):
		_adopt_runtime.call_deferred(node)


func _adopt_runtime(node: Node) -> void:
	var host := land()
	if not is_instance_valid(node) or node.is_queued_for_deletion() or host == null:
		return
	if not host.is_inside_tree() or not host.is_in_group("active_land") or node.has_meta("wid"):
		return
	if node.get_parent() != host.get_parent():
		return
	# wid below is the land-memory key. The eid is the run id (owner/sN), unless
	# the spawner already stamped one. An authored row never comes through here.
	if Entity.eid_of(node) == "":
		Entity.claim(node, &"unit", str(node.get_meta("owner_eid", "")))
	node.reparent(props)
	_extra_n += 1
	var wid := "x|%s|%d" % [str(node.get_meta("unit_id", "")), _extra_n]
	while _extra.has(wid) or _nodes.has(wid):
		_extra_n += 1
		wid = "x|%s|%d" % [str(node.get_meta("unit_id", "")), _extra_n]
	var metas := {}
	for key in _UNIT_METAS:
		if node.has_meta(key):
			metas[key] = node.get_meta(key)
	_extra[wid] = metas
	_adopt_node(wid, node)
	_stamp_room(node)


func _restore_extra() -> void:
	if _extra.is_empty():
		return
	var packed := load(_UNIT_SCENE) as PackedScene
	if packed == null:
		return
	for wid_v in _extra.keys():
		_make_extra(packed, str(wid_v))


func _make_extra(packed: PackedScene, wid: String) -> void:
	var rec: Variant = _ents.get(wid)
	if not rec is Dictionary or not (rec as Dictionary).has("pos"):
		_extra.erase(wid)
		return
	var node := packed.instantiate() as CharacterBody2D
	var metas: Dictionary = _extra[wid]
	for key in metas:
		var value: Variant = metas[key]
		if value is float and value == floorf(value):
			value = int(value)
		node.set_meta(str(key), value)
	var pos: Array = (rec as Dictionary).pos
	node.position = Vector2(float(pos[0]), float(pos[1]))
	props.add_child(node)
	_adopt_node(wid, node)
	var n := int(wid.get_slice("|", 2))
	_extra_n = maxi(_extra_n, n)


func _apply(node: Node, rec: Dictionary) -> void:
	if bool(rec.get("gone", false)):
		node.queue_free()
		return
	var pos: Array = rec.get("pos", [])
	if _is_unit(node):
		if pos.size() == 2:
			(node as Node2D).position = Vector2(float(pos[0]), float(pos[1]))
		if bool(rec.get("corpse", false)):
			node.set("hp", 0)
			if node.has_method("_become_corpse"):
				node.call("_become_corpse")
		elif rec.has("hp"):
			node.set("hp", clampi(int(rec.hp), 1, maxi(1, int(node.get("max_hp")))))
		_stamp_room(node)
		return
	if node.is_in_group("trap_units") and node.has_method("apply_land"):
		node.call("apply_land", rec)
	else:
		_PS.apply_fields(node, rec)
		if node.has_method("restore"):
			node.call("restore", rec)
		if bool(rec.get("open", false)) and props.has_method("_show_opened"):
			props.call("_show_opened", node)
	if rec.has("sign"):
		props.get("_signs").set_sign(node, int(rec.sign))
	if rec.has("vis"):
		_ObjArt.set_state(node.get_node_or_null("Visual") as Sprite2D, str(rec.vis))
	if rec.has("state") and node.has_method("load_memory"):
		node.call("load_memory", rec.state)
	if rec.has("on") and node is Area2D:
		(node as Area2D).set_deferred("monitoring", bool(rec.on))
	if pos.size() == 2 and node is Node2D:
		(node as Node2D).position = Vector2(float(pos[0]), float(pos[1]))
		_stamp_room(node)


func _stamp_room(node: Node) -> void:
	var at := (node as Node2D).position
	node.set_meta("room_x", floori(at.x / ROOM_W))
	node.set_meta("room_y", floori(at.y / ROOM_H))


func _is_unit(node: Node) -> bool:
	return node is CharacterBody2D and node.has_method("is_alert")


func _moves(node: Node) -> bool:
	return node.is_in_group("floor_box") or node.is_in_group("levitatable")


func _capture_node(node: Node) -> Dictionary:
	var at := (node as Node2D).position if node is Node2D else Vector2.ZERO
	if _is_unit(node):
		var rec := {"pos": [at.x, at.y]}
		if bool(node.get("_dead")):
			rec["corpse"] = true
		else:
			rec["hp"] = int(node.get("hp"))
		return rec
	if node.is_in_group("trap_units") and node.has_method("land_record"):
		return node.call("land_record")
	if node.has_method("land_record") and "_fields_live" in node:
		return node.call("land_record")
	return _PS.record(node)


## Wall cell centre (world px) that broke, from wall_span.gd.
func note_broken(rect: Rect2) -> void:
	var c := rect.get_center()
	_broken["%d,%d" % [floori(c.x / TILE), floori(c.y / TILE)]] = true


func _restore_broken() -> void:
	var solids := land().get_node_or_null("Solids")
	if solids != null:
		restore_broken_in(solids.get_children())


## Breaks the remembered cells again inside these wall bodies (a land load,
## or walls meshed again by play_land.remesh).
func restore_broken_in(bodies: Array) -> void:
	if _broken.is_empty():
		return
	var walls: Array = []
	for child in bodies:
		if is_instance_valid(child) and child.has_method("break_at") and child.has_method("covers"):
			walls.append(child)
	for key in _broken:
		var parts := str(key).split(",")
		var at := Vector2((float(parts[0]) + 0.5) * TILE, (float(parts[1]) + 0.5) * TILE)
		for wall in walls:
			if is_instance_valid(wall) and wall.covers(at):
				wall.break_at(at)
				break


func set_flag(key: String, value: Variant) -> void:
	_flags[key] = value


func flag(key: String, fallback: Variant = null) -> Variant:
	return _flags.get(key, fallback)


func _restore_drops() -> void:
	_make_drops(_saved.get("drops", []))


func _make_drops(rows: Array) -> void:
	for row_v in rows:
		if not row_v is Dictionary:
			continue
		var row: Dictionary = row_v
		var pos: Array = row.get("pos", [0, 0])
		var drop := _Drop.new()
		drop.item_id = str(row.get("id", ""))
		drop.stack = maxi(1, int(row.get("n", 1)))
		drop.auto = bool(row.get("auto", true))
		if row.has("mult_hp"):
			drop.set_meta("mult_hp", float(row.mult_hp))
		if row.has("eid"):
			drop.set_meta("eid", str(row.eid))
		props.add_child(drop)
		drop.position = Vector2(float(pos[0]), float(pos[1]))
		drop.velocity = Vector2.ZERO
		_stamp_room(drop)


func _restore_fog() -> void:
	var fog := _fog()
	var data: Dictionary = _saved.get("fog", {})
	var memory: Dictionary = _saved.get("fog_mem", {})
	if fog and fog.has_method("restore_land"):
		fog.restore_land(land(), data, memory)
	_hidden = _FogSight.restore_ghosts(land(), _saved.get("ghosts", [])) if _saved.has("ghosts") else {}


func _fog() -> Node:
	if not props.is_inside_tree():
		return null
	return props.get_tree().get_first_node_in_group("fog")


## The stable is already up when a save is loaded onto it.
func restore_live(snapshot: Dictionary) -> void:
	_load(snapshot)
	after_doors()
	for wid in _nodes:
		var node: Variant = _nodes[wid]
		var rec: Variant = _ents.get(wid)
		if is_instance_valid(node) and rec is Dictionary:
			_apply(node, rec)
	for child in props.get_children():
		if child is _Drop:
			child.queue_free()
	_restore_drops()
	_restore_fog()
	for wid in _hidden:
		var node: Variant = _nodes.get(wid)
		if is_instance_valid(node):
			_FogSight.hide_restored(node)
	_restore_extra()
	var fog := _fog()
	if fog and fog.has_method("rewatch"):
		fog.rewatch(land())
	after_plan()


## What capture() stores for one live node. Entity.snapshot delegates here.
func capture_one(node: Node) -> Dictionary:
	if node == null or not is_instance_valid(node):
		return {}
	return _capture_node(node)


## Puts a capture_one dict back. The same path as a land restore.
func apply_one(node: Node, rec: Dictionary) -> void:
	if node == null or not is_instance_valid(node):
		return
	_apply(node, rec)


## A room leaves (streaming): its remembered nodes (units, boxes, traps,
## runtime units) and drops go into memory and are freed. Doors and walls are
## play_land's. Returns how many nodes left.
func unload_room(cell: Vector2i) -> int:
	var n := 0
	for wid in _nodes.keys():
		var node_v: Variant = _nodes[wid]
		if not is_instance_valid(node_v) or (node_v as Node).is_queued_for_deletion():
			continue
		var node: Node = node_v
		if not _in_room(node, cell):
			continue
		var rec := _capture_node(node)
		if rec.is_empty():
			_ents.erase(wid)
		else:
			_ents[wid] = rec
		_nodes.erase(wid)
		_parked[wid] = true
		node.get_parent().remove_child(node)
		node.queue_free()
		n += 1
	var key := "%d,%d" % [cell.x, cell.y]
	var drops: Array = _parked_drops.get(key, [])
	for child in props.get_children():
		if child is _Drop and not child.is_queued_for_deletion() and _in_room(child, cell):
			if not bool(child.get_meta("taken", false)):
				drops.append(child.snapshot())
			props.remove_child(child)
			child.queue_free()
			n += 1
	if not drops.is_empty():
		_parked_drops[key] = drops
	return n


## Queued rows that had not spawned when their room left.
func park(rows: Array) -> void:
	for row_v in rows:
		var wid := str((row_v as Dictionary).get("wid", ""))
		if wid != "":
			_parked[wid] = true


## The plan rows of a room that comes back, for land_props to spawn; runtime
## units and drops of that room are made here.
func reload_room(cell: Vector2i) -> Array:
	var rows: Array = []
	var packed: PackedScene = null
	for wid in _parked.keys():
		var rec: Variant = _ents.get(wid)
		var at := Vector2i(-1048576, -1048576)
		if rec is Dictionary and (rec as Dictionary).has("pos"):
			var pos: Array = rec.pos
			at = Vector2i(floori(float(pos[0]) / ROOM_W), floori(float(pos[1]) / ROOM_H))
		elif _rows.has(wid):
			var room: Array = (_rows[wid] as Dictionary).get("room", [0, 0])
			at = Vector2i(int(room[0]), int(room[1]))
		if at != cell:
			continue
		_parked.erase(wid)
		if _extra.has(wid):
			if packed == null:
				packed = load(_UNIT_SCENE) as PackedScene
			_make_extra(packed, str(wid))
		elif _rows.has(wid):
			rows.append(_rows[wid])
	var key := "%d,%d" % [cell.x, cell.y]
	if _parked_drops.has(key):
		_make_drops(_parked_drops[key])
		_parked_drops.erase(key)
	return rows


func _in_room(node: Node, cell: Vector2i) -> bool:
	if not node is Node2D:
		return false
	var at := (node as Node2D).position
	return floori(at.x / ROOM_W) == cell.x and floori(at.y / ROOM_H) == cell.y


func capture() -> Dictionary:
	var ents := _ents.duplicate(true)
	var extra := {}
	for wid in _parked:
		if _extra.has(wid):
			extra[wid] = _extra[wid]
	for wid in _nodes:
		var node_v: Variant = _nodes[wid]
		if not is_instance_valid(node_v) or (node_v as Node).is_queued_for_deletion():
			if _extra.has(wid):
				ents.erase(wid)
			else:
				ents[wid] = {"gone": true}
			continue
		var node: Node = node_v
		if _extra.has(wid):
			extra[wid] = _extra[wid]
		var rec := _capture_node(node)
		if rec.is_empty():
			ents.erase(wid)
		else:
			ents[wid] = rec
	var doors := {}
	var root := land().get_node_or_null("Doors")
	if root:
		for body in root.get_children():
			var key := str(body.get_meta("land_door_key", body.name))
			doors[key] = body.snapshot() if body.has_method("snapshot") else _PS.door_record(body)
	var drops: Array = []
	for child in props.get_children():
		if child is _Drop and not bool(child.get_meta("taken", false)) and not child.is_queued_for_deletion():
			drops.append(child.snapshot())
	for key in _parked_drops:
		drops.append_array(_parked_drops[key])
	var out := {
		"version": VERSION,
		"ents": ents,
		"doors": doors,
		"broken": _broken.keys(),
		"drops": drops,
		"flags": _flags.duplicate(true),
		"xp_left": (props.get("_xp_left") as Dictionary).duplicate(),
		"extra": extra,
		"ghosts": _FogSight.capture_ghosts(land()),
	}
	var fog := _fog()
	if fog and fog.has_method("capture_land"):
		out["fog"] = fog.capture_land(land())
		out["fog_mem"] = fog.capture_memory(land())
	else:
		for key in ["fog", "fog_mem"]:
			if _saved.has(key):
				out[key] = _saved[key]
	return out


func store() -> void:
	var ws := _ws()
	if ws:
		ws.store(land_id, capture())


func _ws() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	return tree.root.get_node_or_null("WorldState") if tree else null
