extends UnitBrain

## UnitTrain: a target that takes damage normally but never dies or wears out.
## tr 1 uses visualTrainArmor and skin 20. Its health bar stays hidden.

func configure() -> void:
	if str(u.get_meta("turn", "")) != "":
		storona = 1.0 if float(u.get_meta("turn")) > 0.0 else -1.0
	else:
		storona = 1.0 if rnd() else -1.0
	u.facing = storona
	if tr == 1:
		u.set("_skin", 20.0)
	u.set("fixed_post", true)
	u.set("_can_lift", false)
	u.set("points", 0)
	u.set_meta("brain", "train")
	# The original visualTrain / visualTrainArmor live in the NPC rig export.
	u.set_meta("rig_name", "trainarmor" if tr == 1 else "train")


func control() -> void:
	u.hp = u.max_hp
	u.set("_armor_hp", u.max_hp)


func forces() -> void:
	vel = Vector2.ZERO


func move_body() -> void:
	pass


func after_move(_pushed: Vector2) -> void:
	vel = Vector2.ZERO


func animate() -> void:
	anim("stay")


func on_die() -> bool:
	u.hp = u.max_hp
	return true
