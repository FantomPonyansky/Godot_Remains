extends RefCounted

## UnitZebra.animate/control for an enemy CharacterBody2D. The host combines
## alpha with its normal tint; this helper never reads or writes host _invis.

var u: CharacterBody2D
var shine := 0
var shine2 := 0
var red := false
var alpha := 0.0

var _shot_shine := -1
var _ai_tick := 0
var _melee := false


func _init(body: CharacterBody2D) -> void:
	u = body
	var row: Dictionary = u._catalog_unit(str(u._species_id))
	red = bool(u.get_meta("red", row.get("red", false)))
	if red:
		shine = 100
		alpha = 1.0


func tick() -> float:
	for _i in maxi(0, int(u._frame_ticks)):
		_tick()
	return alpha


func _tick() -> void:
	_ai_tick += 1
	# UnitZebra.control: infravision and a downed/dead state reveal the zebra.
	if shine < 100 and Effects.stat("infravis", 0.0) > 0.0:
		shine = 100
	if bool(u._dead) or bool(u._downed):
		shine = 100
	if red:
		alpha = 1.0
		return
	# UnitZebra.animate: a separate advancing counter, not the state countdown.
	if shine < 150 and _ai_tick % 10 == 5 and _moving() and _show_this():
		shine += 15 if u.velocity.length() > 300.0 else 5
		shine2 = 20
		if _melee:
			shine = maxi(shine, 100)
	_melee = false
	if _shot_shine >= 0:
		shine = _shot_shine
		_shot_shine = -1
	if shine2 > 0:
		shine2 -= 1
	elif shine > 0:
		shine -= 1
	var target := float(shine) / 100.0
	if target - alpha < 0.1:
		alpha = target
	else:
		alpha += 0.1
	alpha = minf(alpha, 1.0)


func on_shot(weapon: Dictionary) -> void:
	_shot_shine = int(weapon.get("shine", 100))


func on_down_or_die() -> void:
	shine = 100


## Notify a melee attack/contact. The original reveals it only while moving in
## the player's sight on an animate tick with aiTCh % 10 == 5.
func on_melee() -> void:
	_melee = true


func invis() -> bool:
	return shine < 15


func _moving() -> bool:
	return absf(u.velocity.x) > 60.0 or absf(u.velocity.y) > 60.0


func _show_this() -> bool:
	var player: Node2D = u._player as Node2D
	if player == null or not is_instance_valid(player):
		player = Run.local_player()
	if player == null or not player.is_inside_tree():
		return false
	var from := u.global_position
	var to := player.global_position
	if u.has_method("_eye_point"):
		to = u._eye_point(player)
	elif u.has_method("_body_center"):
		to = u._body_center(player)
	else:
		to.y -= 40.0
	from.y -= float(u.get("body_size").y) * 0.6
	if from.distance_squared_to(to) > 1000.0 * 1000.0:
		return false
	var world := u.get_world_2d()
	if world == null:
		return false
	var query := PhysicsRayQueryParameters2D.create(from, to, 1)
	query.collide_with_areas = false
	return world.direct_space_state.intersect_ray(query).is_empty()
