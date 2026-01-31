extends Node

@export var ball:BallBodyBase

func hit_reg(data):
	var victim=data["VICTIM"]
	var attacker=data["ATTACKER"]
	var dir = data["DIRECTION"]
	var knockback = data["KNOCKBACK"]
	var self_knockback = data["SELF_KNOCKBACK"]
	var crit_chance = data["CRIT_CHANCE"]
	var crit_multiplier = data["CRIT_MULTIPLIER"]
	var dmg = data["DAMAGE"]
	
	if victim==ball:
		ball.set_velocity( dir* (ball.get_velocity().length()+knockback))
		ball.got_hit.emit()
			
	elif attacker==ball:
		ball.set_velocity(-dir* (ball.get_velocity().length()+self_knockback))



func _enter_tree():
	EventManager.hit.connect(hit_reg)
	
