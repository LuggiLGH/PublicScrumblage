extends Node

@export var immune:bool=false
@export var crit_immune:bool=false
@export var ball:BallBodyBase
@export var health_manager:HealthManager
@export var hitstop:float=0.15
@export var critstop:float=0.5
@export var damage_scale:float=1.0


signal damaged

func hit_reg(data):
	if immune:
		return
	var victim=data["VICTIM"]
	var attacker=data["ATTACKER"]
	var dir = data["DIRECTION"]
	var knockback = data["KNOCKBACK"]
	var self_knockback = data["SELF_KNOCKBACK"]
	var crit_chance = data["CRIT_CHANCE"]
	var crit_multiplier = data["CRIT_MULTIPLIER"]
	var dmg = data["DAMAGE"]
	var val_hitstop = data.get("HITSTOP_OVERRIDE",hitstop)
	var type = data["TYPE"]
	if victim==ball:
		ball.set_velocity( dir* (ball.get_velocity().length()+knockback))
		ball.got_hit.emit()
		HitstopManager.set_histop(val_hitstop)
		var critted=false
		if randf()<crit_chance and crit_immune==false:
			critted=true
			EventManager.critted.emit(ball)
			EventManager.critter.emit(attacker)
			dmg=int(max(ceil(float(dmg)*crit_multiplier),1))
			ball.set_velocity(ball.get_velocity().normalized())
			PopUpManager.damage_number(dmg, ball.global_position, "CRIT")
			HitstopManager.set_histop(critstop)
		else:
			if damage_scale<1.0:	
				var reduced_dmg=int(max(round(float(dmg)*damage_scale),1))
				if reduced_dmg<dmg:
					
					PopUpManager.damage_number(reduced_dmg, ball.global_position,"REDUCED")
				else:
					PopUpManager.damage_number(dmg, ball.global_position)
			else:
				PopUpManager.damage_number(dmg, ball.global_position)
			
		EventManager._successfully_damaged_.emit(attacker,victim,type)
		damaged.emit(dmg,critted)
	elif attacker==ball:
		if self_knockback>0.0:
			ball.set_velocity(-dir* (ball.get_velocity().length()+self_knockback))



func _enter_tree():
	EventManager.hit.connect(hit_reg)
	damaged.connect(health_manager.hurt)
	health_manager.health_changed.connect(check_dead)
	
	
func check_dead(health):
	if health<=0:
		ball.queue_free()
