extends RefCounted

## Unit.replic for an enemy CharacterBody2D. Call tick() once per 30 Hz tick,
## or once per rendered frame; the latter loops over body._frame_ticks.

const StoryText := preload("res://scripts/story/story_text.gd")

var u: CharacterBody2D
## The host copies enemy_zebra.alpha here after tick() for a zebra.
var alpha := 1.0
var t_replic := 0
var id_replic := ""

var _replic_ready := false
var _bark: Label = null
var _bark_left := 0


func _init(body: CharacterBody2D) -> void:
	u = body
	# AS3 int conversion truncates Math.random() * 100 - 50 toward zero.
	t_replic = int(Rng.randf(&"fx") * 100.0 - 50.0)


func tick() -> void:
	for _i in maxi(0, int(u._frame_ticks)):
		_tick()


func _tick() -> void:
	if _bark_left > 0:
		_bark_left -= 1
		if _bark_left == 0 and is_instance_valid(_bark):
			_bark.visible = false
	if is_instance_valid(_bark):
		_bark.modulate.a = alpha
	# UnitRaider.control returns at sost 3 before decrementing t_replic.
	if not bool(u._dead):
		t_replic -= 1


func replic(act: String) -> void:
	if bool(u._dead) and act != "die":
		return
	if id_replic == "" and not _replic_ready:
		_load_replic()
	if id_replic == "":
		return
	# Call die before setting the host's _dead flag (Unit calls it at sost 1).
	if bool(u._dead):
		return
	if act == "dam" and Rng.randf(&"fx") < 0.05:
		t_replic = 0
	elif act == "die" and Rng.randf(&"fx") < 0.5:
		t_replic = 0
	if t_replic > 0:
		return
	t_replic = (50 + int(Rng.randf(&"fx") * 100.0)) if act == "attack" else (110 + int(Rng.randf(&"fx") * 150.0))
	var text := StoryText.bark(id_replic, act)
	if text != "":
		_say(text)


func _load_replic() -> void:
	_replic_ready = true
	if u.has_meta("replic"):
		id_replic = str(u.get_meta("replic"))
		return
	var row: Dictionary = u._catalog_unit(str(u._species_id))
	var vis: Variant = row.get("vis", {})
	if vis is Dictionary:
		id_replic = str(vis.get("replic", row.get("replic", "")))
	else:
		id_replic = str(row.get("replic", ""))


func _say(text: String) -> void:
	if not is_instance_valid(_bark):
		_bark = Label.new()
		_bark.add_theme_font_size_override("font_size", 14)
		_bark.add_theme_color_override("font_color", Color.WHITE)
		_bark.add_theme_color_override("font_outline_color", Color.BLACK)
		_bark.add_theme_constant_override("outline_size", 4)
		_bark.z_as_relative = false
		_bark.z_index = 61
		u.add_child(_bark)
	_bark.text = text
	_bark.modulate.a = alpha
	_bark.visible = true
	_bark.reset_size()
	_bark.position = Vector2(-_bark.size.x * 0.5, -110.0)
	_bark_left = 90 + text.length() * 2
