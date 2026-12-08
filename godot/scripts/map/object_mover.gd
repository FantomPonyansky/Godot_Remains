extends Node

## Interact.move for any object with a <move> child. Unlike platform_mover,
## this changes only its owner's position; a knop remains a shootable button.
const TPS := 30.0
const TILE := 40.0

var beg := Vector2.ZERO
var end := Vector2.ZERO
var t_stay := 10.0
var t_move := 100.0
var move_st := 0
var _t := 0.0
var _dt := 1.0
var _owner: Node2D


func setup(node: Node2D, row: Dictionary) -> void:
	_owner = node
	beg = _owner.position
	end = beg
	var mv: Dictionary = row.get("move", {})
	end = beg + Vector2(float(str(mv.get("dx", "0"))), float(str(mv.get("dy", "0")))) * TILE
	t_stay = float(str(mv.get("tstay", "10")))
	t_move = maxf(float(str(mv.get("tmove", "100"))), 1.0)
	if mv.has("on"):
		move_st = 4


## Interact.t_move and moveSt survive room streaming through map_prop.
func memory_state() -> Dictionary:
	return {"st": move_st, "t": _t}


func load_memory(rec: Dictionary) -> void:
	move_st = int(rec.get("st", move_st))
	_t = float(rec.get("t", _t))
	_owner.position = _at()


func _physics_process(delta: float) -> void:
	if move_st <= 0 or GameState.paused:
		return
	var k := delta * TPS
	if _dt < 1.0:
		_dt = minf(_dt + 0.1 * k, 1.0)
	_owner.position = _at()
	_t += _dt * k
	if _t >= (t_stay + t_move) * 2.0:
		_t = 0.0


## Interact.move: stand at each end, then travel between them linearly.
func _at() -> Vector2:
	var f := 0.0
	var cycle := (t_stay + t_move) * 2.0
	if _t < t_stay:
		if move_st == 2 or move_st == 3:
			move_st = 0
	elif _t < t_stay + t_move:
		f = (_t - t_stay) / t_move
	elif _t < t_stay + t_move + t_stay:
		f = 1.0
		if move_st == 1 or move_st == 3:
			move_st = 0
	elif _t < cycle:
		f = (cycle - _t) / t_move
	return beg + (end - beg) * f
