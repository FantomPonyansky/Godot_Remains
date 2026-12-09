extends Node

## Persistent scene runner: survives the transition into game.tscn.
## Prints CHECK tutorial_organs: ok N fail M.

class Runner extends Node:
	var tree: SceneTree
	var ok := 0
	var fail := 0

	func _ready() -> void:
		tree = get_tree()
		tree.create_timer(90.0, true, false, true).timeout.connect(func() -> void:
			print("CHECK tutorial_organs: ok 0 fail 1 (timeout)")
			tree.quit(1))
		_run.call_deferred()

	func _check(yes: bool, message: String) -> void:
		if yes:
			ok += 1
		else:
			fail += 1
			print("FAIL ", message)

	func _run() -> void:
		preload("res://scripts/intro_screen.gd").pending = false
		tree.change_scene_to_file("res://scenes/game.tscn")
		var settled := 0
		for i in range(3600):
			await tree.physics_frame
			var ready := tree.get_first_node_in_group("player") != null \
				and tree.get_first_node_in_group("active_land") != null and not WorldState.resuming()
			settled = settled + 1 if ready else 0
			if settled >= 60:
				break
		_check(Run.local_player() != null, "player loaded")
		GameState.reset_run()
		Travel.reset_run()
		Run.cur_land_id = "begin"
		Run.no_med = true
		for part in ["head", "torso", "legs", "blood"]:
			GameState._write_pool(part, 100.0)
			GameState._wound(part, 1000000.0)
			_check(GameState._read_pool(part) == float(GameState.NOMED_MIN[part]), part + " keeps its pre-camp damage floor")
			_check(not GameState._dead, part + " not fatal before first camp")
		Run.no_med = false
		GameState._wound("head", 1000000.0)
		_check(GameState._read_pool("head") == 1.0, "post-camp fatal organ clamped")
		_check(GameState._dead, "post-camp organ can fail")
		print("CHECK tutorial_organs: ok %d fail %d" % [ok, fail])
		tree.quit(0 if fail == 0 else 1)

func _ready() -> void:
	var runner := Runner.new()
	get_tree().root.add_child.call_deferred(runner)
