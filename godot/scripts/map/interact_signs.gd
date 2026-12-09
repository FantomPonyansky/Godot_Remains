extends RefCounted
## Interact.sign: an object with sign > 0 (map attr sign or the script command
## sign) emits the sign<N> particle every 30 ticks while helpMess is on, until
## its main action (actOsn) clears it.

const PERIOD := 30
const _ImpMess := preload("res://scripts/imp_mess.gd")
const _PS := preload("res://scripts/prop_state.gd")
const OVERLAY_Z := 90

var _nodes: Array = []
var _acc := 0.0


func set_sign(node: Node, sign: int) -> void:
	if node == null:
		return
	_PS.put(node, "sign", sign)
	node.set_meta("sign", sign)
	if sign > 0:
		if not _nodes.has(node):
			_nodes.append(node)
			node.set_meta("t_sign", 0)
	else:
		_nodes.erase(node)


func clear(node: Node) -> void:
	if node == null or not node.has_meta("sign"):
		return
	_PS.put(node, "sign", 0)
	node.set_meta("sign", 0)


## point: Callable(node) -> Vector2, the object's centre.
func tick(tree: SceneTree, delta: float, point: Callable) -> void:
	if _nodes.is_empty():
		return
	_acc += delta * 30.0
	while _acc >= 1.0:
		_acc -= 1.0
		var help := _ImpMess.help_on()
		for i in range(_nodes.size() - 1, -1, -1):
			var node_v: Variant = _nodes[i]
			if not is_instance_valid(node_v) or int((node_v as Node).get_meta("sign", 0)) <= 0:
				_nodes.remove_at(i)
				continue
			var node: Node = node_v
			var t := int(node.get_meta("t_sign", 0))
			if t <= 0:
				t = PERIOD
				if help:
					Fx.particles("sign%d" % int(node.get_meta("sign", 1)), point.call(node), {"source": node, "world_overlay": OVERLAY_Z})
			node.set_meta("t_sign", t - 1)
