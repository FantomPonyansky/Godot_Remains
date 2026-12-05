extends Node

## Training-room and UnitTrain regression. Run with run_checks' sandbox user dir.

const UserDir := preload("res://scripts/user_dir.gd")
const Flags := preload("res://scripts/map/room_flags.gd")
const Spawn := preload("res://scripts/map/land_spawn.gd")
const Player := preload("res://scripts/player.gd")
const Enemy := preload("res://scenes/enemy.tscn")

var _ok := 0
var _fails: Array[String] = []
var _player: CharacterBody2D
var _land: Node2D
var _inventory_state: Dictionary
var _condition_state: Dictionary
var _pools_state: Dictionary


func _ready() -> void:
	if not UserDir._sandbox:
		print("FAIL test_shooting_range changes inventory; use -- --user-dir=<scratch>")
		_finish()
		return
	_inventory_state = Inventory.get_state()
	_condition_state = Condition.get_state()
	_pools_state = GameState.get_pools_state()
	_land = Node2D.new()
	_land.add_to_group("active_land")
	_land.set_meta(Flags.META, {Vector2i.ZERO: {"train": true}})
	add_child(_land)
	_player = (load("res://scenes/player.tscn") as PackedScene).instantiate() as CharacterBody2D
	# A fixture inventory, so the sandbox's starter kit cannot overwrite our selection.
	Inventory.set_state({})
	add_child(_player)
	_player.set_physics_process(false)
	_player.set_process(false)
	_test_weapons()
	_test_magic_and_immunity()
	await _test_dummy()
	Inventory.set_state(_inventory_state)
	Condition.set_state(_condition_state)
	GameState.set_pools_state(_pools_state)
	_finish()


func _check(good: bool, label: String) -> void:
	if good:
		_ok += 1
	else:
		_fails.append(label)


func _test_weapons() -> void:
	var w: Dictionary = Inventory.weapon_def("p9mm")
	_check(not w.is_empty() and str(w.get("ammo", "")) == "p9", "9mm pistol catalog")
	Inventory.add("p9mm")
	Inventory.add("p9", 24)
	_player._weapons_c._weapons = [w]
	_player._weapons_c._weapon_i = 0
	_player._weapons_c._mag_rounds["p9mm"] = 8
	var reserve := Inventory.count("p9")
	_check(_player._weapons_c._pay(w), "loaded pistol fires")
	_player._weapons_c._commit_magazine(w)
	_check(int(_player._weapons_c._mag_rounds["p9mm"]) == 7, "shot spends magazine round")
	_check(Inventory.count("p9") == reserve + 1, "training shot refunds one round to reserve ammunition")
	Condition.fresh_weapon("p9mm")
	var hp := Condition.weapon_hp("p9mm")
	Condition._wear_weapon("p9mm", 0.5)
	_check(is_equal_approx(Condition.weapon_hp("p9mm"), hp), "training shot preserves weapon condition")

	Inventory.add("hgren", 2)
	Inventory.add("hgren")
	var grenade: Dictionary = Inventory.weapon_def("hgren")
	_check(_player._weapons_c._pay(grenade), "grenade spends its own inventory item")
	_check(Inventory.count("hgren") == 2, "one grenade is consumed before firing")
	_player._weapons_c._refund_training_throw(grenade)
	_check(Inventory.count("hgren") == 3, "training throw refunds grenade")
	Inventory.spend("hgren", 3)
	_check(not _player._weapons_c._pay(grenade), "zero grenades cannot throw despite shared ammo counter")
	Inventory.add("hgren")
	_player._weapons_c._weapons = [grenade]
	_player._weapons_c._weapon_i = 0
	_player._weapons_c._throw_last_id = "hgren"
	_player._weapons_c._throw_armed = true
	var projectiles_before := _player.get_tree().current_scene.get_child_count()
	LocalInput.inject_down(&"grenade")
	LocalInput._freeze()
	await get_tree().physics_frame
	LocalInput.inject_up(&"grenade")
	_check(Inventory.count("hgren") == 1, "quick-throw grenade is refunded in training")
	_check(_player.get_tree().current_scene.get_child_count() > projectiles_before and _player._weapons_c._throw_cd > 0, "quick-throw launches a projectile")

	_land.set_meta(Flags.META, {Vector2i.ZERO: {"train": false}})
	Inventory.spend("hgren", Inventory.count("hgren"))
	Inventory.add("hgren", 2)
	_check(_player._weapons_c._pay(grenade), "grenade works outside training")
	_player._weapons_c._refund_training_throw(grenade)
	_check(Inventory.count("hgren") == 1, "grenade stays spent outside training")
	Condition._wear_weapon("p9mm", 0.5)
	_check(Condition.weapon_hp("p9mm") < hp, "weapon wears outside training")
	_land.set_meta(Flags.META, {Vector2i.ZERO: {"train": true}})


func _test_magic_and_immunity() -> void:
	GameState.god = false
	GameState.magic = 100.0
	GameState.mana_hp = 100.0
	GameState.pay_spell(10.0, 20.0)
	_check(is_equal_approx(GameState.magic, 90.0), "training spell spends regenerating magic")
	_check(is_equal_approx(GameState.mana_hp, 100.0), "training spell preserves permanent mana")
	GameState.health = 200
	_player._invuln = 0
	_player.control_off = false
	var hit := HitInfo.make(50.0)
	hit.resisted = true
	_player.take_hit(hit)
	_check(GameState.health == 200, "training player takes no damage")
	_land.set_meta(Flags.META, {Vector2i.ZERO: {"base": true}})
	_player.take_hit(hit)
	_check(GameState.health == 200, "base player takes no damage")
	_land.set_meta(Flags.META, {Vector2i.ZERO: {"train": true}})


func _test_dummy() -> void:
	var room := {
		"name": "training_test", "x": 0, "y": 0,
		"objs": [{"tip": "unit", "id": "training", "x": 8, "y": 20, "attrs": {"tr": 1}, "kids": []}],
	}
	var plan: Dictionary = Spawn.plan({"land_id": "training_test", "land_dif": 25, "glob_dif": 10}, [room])
	_check(plan.rows.size() == 1, "dummy is a combat spawn row")
	if plan.rows.is_empty():
		return
	var row: Dictionary = plan.rows[0]
	_check(str(row.get("cat", "")) == "unit" and bool(row.get("supported", false)), "dummy has a supported unit catalog row")
	_check(int(row.get("level", -1)) == 0 and int(row.get("hero", -1)) == 0, "dummy ignores room level and hero rolls")
	var dummy := Enemy.instantiate() as CharacterBody2D
	dummy.position = Vector2(320, 820)
	dummy.set_meta("unit_id", str(row.unit_id))
	dummy.set_meta("tr", int(row.tr))
	dummy.set_meta("level", int(row.level))
	dummy.set_meta("hero", int(row.hero))
	dummy.name = "TrainingTarget"
	add_child(dummy)
	dummy.set_physics_process(false)
	_check(dummy.max_hp == 500 and dummy.hp == 500, "dummy has 500 base HP")
	_check(dummy.points == 0, "dummy gives no XP or score")
	_check(is_equal_approx(float(dummy.get("_skin")), 20.0), "armored dummy has skin 20")
	_check(dummy.rig != null and str(dummy.get_meta("rig_name", "")) == "trainarmor", "armored dummy uses trainarmor rig")
	_check(not dummy.get_node("HpBar").visible and not dummy.get_node("HpBar").is_processing(), "dummy health bar stays hidden")
	var registered := GameState.enemies_remaining
	var hit := HitInfo.make(5000.0)
	hit.resisted = true
	dummy.take_hit(hit)
	_check(not bool(dummy.get("_dead")) and dummy.hp == 500, "lethal hit resets dummy HP without death")
	_check(GameState.enemies_remaining == registered, "dummy hit does not count as an enemy kill")
	_check(int(Fx.counts.get("float_number", 0)) > 0, "dummy hit emits a floating damage number")
	dummy.set("_armor_hp", 0.0)
	dummy._ai().control()
	_check(is_equal_approx(float(dummy.get("_armor_hp")), 500.0), "dummy restores armor HP")
	dummy.free()


func _finish() -> void:
	print("CHECK shooting_range: ok %d fail %d" % [_ok, _fails.size()])
	for why in _fails:
		print("FAIL ", why)
	get_tree().quit(0 if _fails.is_empty() else 1)
