extends "res://Balls/Fighters/Vee/vee_script.gd"


func grapple_damage(victim):
	if victim!=grappling:
		return
	var dir = ball.global_position.direction_to(victim.global_position)
	var data_dict={"DAMAGE":4,
				"ATTACKER":ball,
				"VICTIM":victim,
				"KNOCKBACK":380,
				"DIRECTION":dir,
				"SELF_KNOCKBACK":ball.get_velocity().length(),
				"CRIT_CHANCE":1.0,
				"CRIT_MULTIPLIER":2,
				"TYPE":["EXPLOSION"],
				"SFX":"",
				"ID":"VEEGRAPPLE",
				"MISC":{"BURN":2}}
	EventManager.hit.emit(data_dict)
