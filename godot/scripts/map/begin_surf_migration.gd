extends RefCounted

## World versions 1-2 kept begin in a special scene and surf at grid origin.
## The merged room document records each Surf room's old address in src_x/src_y.
## The hand-edited layout need not keep a uniform room-grid offset.
const SHIFT := Vector2i(4, 1)
const ROOM := Vector2(1920.0, 1000.0)
const RoomFile := preload("res://scripts/map/room_file.gd")
const Registry := preload("res://scripts/map/land_registry.gd")


static func apply(data: Dictionary) -> Dictionary:
	var out := data.duplicate(true)
	var lands: Dictionary = out.get("lands", {})
	var was_surf := str(out.get("land", "")) == "surf"
	if lands.has("surf"):
		lands["begin"] = _merge(lands.get("begin", {}), _surf(lands.surf))
		lands.erase("surf")
	if was_surf:
		out["land"] = "begin"
		for field in ["pos", "room"]:
			var pos: Array = out.get(field, [])
			if pos.size() == 2:
				var cell := Vector2i(floori(float(pos[0]) / ROOM.x), floori(float(pos[1]) / ROOM.y))
				_shift_point(out, field, _cell(cell) - cell)
	return out


static func _merge(old: Dictionary, added: Dictionary) -> Dictionary:
	var out := old.duplicate(true)
	# The special Begin scene names back-room pixels directly; regular Surf
	# fog uses room_address keys. Only the latter needs a different shift.
	for field in ["fog", "fog_mem"]:
		var old_cells: Dictionary = out.get(field, {})
		var mapped := {}
		for key_v in old_cells:
			var parts := str(key_v).split(":")
			if parts.size() == 4 and parts[0].is_valid_int() and parts[1].is_valid_int() and parts[2].is_valid_int():
				var at := _cell(Vector2i(int(parts[1]), int(parts[2])))
				mapped["0:%d:%d:%s" % [at.x, at.y, parts[3]]] = old_cells[key_v]
			else:
				mapped[key_v] = old_cells[key_v]
		out[field] = mapped
	for field in ["ents", "doors", "extra", "fog", "fog_mem", "xp_left"]:
		var into: Dictionary = out.get(field, {})
		into.merge(added.get(field, {}), true)
		out[field] = into
	for field in ["broken", "drops", "ghosts"]:
		var rows: Array = out.get(field, [])
		rows.append_array(added.get(field, []))
		out[field] = rows
	var flags: Dictionary = out.get("flags", {})
	for key in added.get("flags", {}):
		var name := str(key)
		var parts := name.split("_", false, 1)
		if name.begins_with("enspawn|"):
			var room_key := name.trim_prefix("enspawn|")
			flags["enspawn|" + _cell_key(room_key)] = added.flags[key]
			continue
		if parts.size() == 2:
			var xy := parts[1].split("_")
			if xy.size() == 2 and xy[0].is_valid_int() and xy[1].is_valid_int():
				var old_cell := Vector2i(floori(float(xy[0]) / ROOM.x), floori(float(xy[1]) / ROOM.y))
				var at := Vector2(float(xy[0]), float(xy[1])) + Vector2(_cell(old_cell) - old_cell) * ROOM
				name = "%s_%d_%d" % [parts[0], int(at.x), int(at.y)]
		flags[name] = added.flags[key]
	out["flags"] = flags
	return out


static func _surf(old: Dictionary) -> Dictionary:
	var out := old.duplicate(true)
	var ents: Dictionary = out.get("ents", {})
	var names := {}
	for wid_v in ents.keys():
		var wid := str(wid_v)
		var rec: Variant = ents[wid_v]
		if not rec is Dictionary:
			continue
		var parts := wid.split("|")
		if parts.size() < 5 or not parts[3].contains(","):
			continue
		var room := _pair(parts[3])
		var feet := _point(parts[4])
		var at := _pair(parts[3])
		if feet.size() == 2:
			at = Vector2i(floori(float(feet[0]) / ROOM.x), floori(float(feet[1]) / ROOM.y))
		var moved := _cell(at) - at
		parts[3] = "[%d, %d]" % [room.x + moved.x, room.y + moved.y]
		if feet.size() == 2:
			feet[0] += moved.x * ROOM.x
			feet[1] += moved.y * ROOM.y
			parts[4] = _string_point(feet)
		_shift_point(rec, "pos", moved)
		var name := "|".join(parts)
		names[name] = rec
		if wid != name and out.get("extra", {}).has(wid):
			out.extra[name] = out.extra[wid]
			out.extra.erase(wid)
	out["ents"] = names
	# Legacy stable-only snapshot IDs (u0, l0, a0...) cannot be matched by
	# position; the new room builder uses ordinary queue_key IDs throughout.
	var doors := {}
	var by_old_key := {}
	for row in _old_doors():
		by_old_key["%s_%d" % [str(row.id), int(row.index)]] = row
	for key_v in out.get("doors", {}):
		if by_old_key.has(str(key_v)):
			var row: Dictionary = by_old_key[str(key_v)]
			var at := _cell(Vector2i(int(row.room[0]), int(row.room[1])))
			var cell: Array = row.cell
			doors["%s:%d,%d:%d,%d" % [str(row.id), at.x, at.y, int(cell[0]), int(cell[1])]] = out.doors[key_v]
		else:
			doors[key_v] = out.doors[key_v]
	out["doors"] = doors
	var broken: Array = out.get("broken", [])
	for i in broken.size():
		broken[i] = _cell_key(str(broken[i]))
	for field in ["fog", "fog_mem", "xp_left"]:
		var into: Dictionary = out.get(field, {})
		var mapped := {}
		for key_v in into:
			var key := str(key_v)
			if key.contains(","):
				mapped[_cell_key(key)] = into[key_v]
			elif key.count(":") == 3:
				var parts := key.split(":")
				var layer := parts[3]
				var cell := _cell(Vector2i(int(parts[1]), int(parts[2])))
				# Fog addresses name logical coordinates, not the folded pixel band.
				mapped["0:%d:%d:%s" % [cell.x, cell.y, layer]] = into[key_v]
			else:
				mapped[key] = into[key_v]
		out[field] = mapped
	for row_v in out.get("drops", []):
		if row_v is Dictionary:
			_shift_world(row_v)
	for row_v in out.get("ghosts", []):
		if not row_v is Dictionary:
			continue
		var row: Dictionary = row_v
		var probe: Array = row.get("probe", [])
		if probe.size() == 2:
			var old_room := Vector2i(floori(float(probe[0]) / ROOM.x), floori(float(probe[1]) / ROOM.y))
			var moved := _cell(old_room) - old_room
			var delta := Vector2(moved) * ROOM
			row.probe = [float(probe[0]) + delta.x, float(probe[1]) + delta.y]
			for part_v in row.get("parts", []):
				var xf: Array = (part_v as Dictionary).get("xf", [])
				if xf.size() == 6:
					xf[4] += delta.x
					xf[5] += delta.y
	return out


static func _old_doors() -> Array:
	var out: Array = []
	var doc: Dictionary = RoomFile.load_doc("rooms_surf")
	for room_v in doc.get("rooms", []):
		var room: Dictionary = room_v
		var at := Vector2i(int(room.get("x", 0)), int(room.get("y", 0)))
		for obj_v in room.get("objs", []):
			var obj: Dictionary = obj_v
			var id := str(obj.get("id", ""))
			if str(Registry.obj(id).get("tip", "")) != "door":
				continue
			out.append({"id": id, "index": out.size(), "room": [at.x, at.y],
				"cell": [int(obj.get("x", 0)), int(obj.get("y", 0))]})
	return out


static func _cell(old: Vector2i) -> Vector2i:
	for room_v in RoomFile.load_doc("rooms_begin").get("rooms", []):
		if not room_v is Dictionary:
			continue
		var room: Dictionary = room_v
		if room.has("src_x") and room.has("src_y") and Vector2i(int(room.src_x), int(room.src_y)) == old:
			return Vector2i(int(room.get("x", 0)), int(room.get("y", 0)))
	# A synthetic migration test, or an edited room without source metadata.
	return old + SHIFT


static func _cell_key(text: String) -> String:
	var p := text.split(",")
	if p.size() != 2 or not p[0].is_valid_int() or not p[1].is_valid_int():
		return text
	var at := _cell(Vector2i(int(p[0]), int(p[1])))
	return "%d,%d" % [at.x, at.y]


static func _shift_world(row: Dictionary) -> void:
	var pos: Array = row.get("pos", [])
	if pos.size() != 2:
		return
	var old := Vector2i(floori(float(pos[0]) / ROOM.x), floori(float(pos[1]) / ROOM.y))
	var moved := _cell(old) - old
	row.pos = [float(pos[0]) + moved.x * ROOM.x, float(pos[1]) + moved.y * ROOM.y]


static func _shift_point(row: Dictionary, field: String, delta: Vector2i) -> void:
	var pos: Array = row.get(field, [])
	if pos.size() == 2:
		row[field] = [float(pos[0]) + delta.x * ROOM.x, float(pos[1]) + delta.y * ROOM.y]


static func _pair(text: String) -> Vector2i:
	var p := text.replace("[", "").replace("]", "").replace("(", "").replace(")", "").split(",")
	return Vector2i(int(p[0]), int(p[1])) if p.size() == 2 else Vector2i.ZERO


static func _point(text: String) -> Array:
	var p := text.replace("(", "").replace(")", "").replace("[", "").replace("]", "").split(",")
	if p.size() != 2:
		return []
	return [float(p[0]), float(p[1])]


static func _string_point(pos: Array) -> String:
	return "(%s, %s)" % [str(pos[0]), str(pos[1])]
