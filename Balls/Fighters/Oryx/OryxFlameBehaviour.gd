extends BehaviourScript

signal connected

var beam_damage:  float = 2.0
var has_exploded: bool  = false

func _ready():
	super()
	## Disable BOTH automatic damagers — all damage handled manually
	sc.set_base_stat("ContactDamager.damage", 0)
	sc.set_base_stat("HitboxDamager.damage", 0)
	sc.set_base_stat("ClashBouncer.cleave", true)
	await delay(4.0)
	if is_instance_valid(ball) and not has_exploded:
		ball.queue_free()
func set_damage(dmg):
	## Half damage — guaranteed crit x2 brings it back to full
	beam_damage = dmg * 0.5
	## Do NOT touch ContactDamager.damage here — keep it at 0

func hit_process(data):
	## ContactDamager still fires this signal on contact even with damage 0
	if data["ATTACKER"] == ball and not has_exploded:
		has_exploded = true
		var victim = data["VICTIM"]
		_deal_flame_damage(victim)
		connected.emit()
		_explode()

func _deal_flame_damage(victim) -> void:
	if not is_instance_valid(victim):
		return
	EventManager.hit.emit({
		"DAMAGE":          beam_damage,
		"ATTACKER":        ball,
		"VICTIM":          victim,
		"KNOCKBACK":       400,
		"DIRECTION":       ball.global_position.direction_to(victim.global_position),
		"SELF_KNOCKBACK":  0,
		"CRIT_CHANCE":     1.0,
		"CRIT_MULTIPLIER": 2.0,
		"TYPE":            ["FIRE"],
		"SFX":             "",
		"ID":              "ORYXFLAME",
		"MISC":            {}
	})

func _explode():
	await get_tree().process_frame

	sc.set_base_stat("ContactDamager.collision_disabled", true)
	sc.set_base_stat("ContactDamager.damage", 0)

	ball.set_velocity(Vector2.ZERO)
	ball.set_collision_layer_value(1, false)
	ball.set_collision_mask_value(1, false)

	for child in ball.get_children():
		if child is Node2D and child.name != "Boom2":
			child.visible = false

	for child in ball.get_children():
		for subchild in child.get_children():
			if subchild is Node2D and child.name != "Boom2":
				subchild.visible = false

	var boom = ball.get_node_or_null("Boom2")
	if boom:
		boom.global_position = ball.global_position
		boom.visible         = true
		var anim = boom.get_node_or_null("AnimationPlayer")
		if anim and anim.has_animation("Boom"):
			anim.play("Boom")
			SoundQueue.play("res://Assets/deltarune explosion.mp3", 1, 0.7)
			await anim.animation_finished

	if is_instance_valid(ball):
		ball.queue_free()
