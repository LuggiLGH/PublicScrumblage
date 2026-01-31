extends Node
@export var enabled=true
@export var ball:BallBodyBase
@export var contact_damage:int=1
@export var knockback:float=0.0
@export var self_knockback:float=0.0
@export var crit_chance:float=0.0
@export var crit_multiplier:float=2.0
@export var hitstop_override:float=-1.0
var ignore_list=[]

func _enter_tree():
	ball.bounce_ball.connect(direct_hit)

func direct_hit(body:BallBodyBase):
	if body.team==ball.team:
		return
	if ignore_list.has(body) or !enabled:
		return
	
	var dir = (ball.global_position.direction_to(body.global_position)).normalized()
	var dealt_damage=contact_damage
	
	var data_dict={"DAMAGE":dealt_damage,
		"ATTACKER":ball,
		"VICTIM":body,
		"KNOCKBACK":knockback,
		"DIRECTION":dir,
		"SELF_KNOCKBACK":self_knockback,
		"CRIT_CHANCE":crit_chance,
		"CRIT_MULTIPLIER":crit_multiplier,
		"TYPE":"CONTACT"}
	if hitstop_override !=-1:
		data_dict["HITSTOP_OVERRIDE"]=hitstop_override
	EventManager.hit.emit(data_dict)
	
