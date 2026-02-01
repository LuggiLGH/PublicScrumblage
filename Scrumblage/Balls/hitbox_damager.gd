extends Node
class_name HitboxDamager
@onready var hitbox:Hitbox = get_parent()
@export var ball:BallBodyBase
@export var damage:int=3.0
@export var knockback:float=70
@export var self_knockback:float=35
@export var crit_chance:float=0.05
@export var crit_multiplier:float=2.0
@export var hitstop_override:float=-1.0


signal hit
signal crit


func _ready():
	hitbox.hit_ball.connect(direct_hit)
	

func direct_hit(body:BallBodyBase):
	if body.team==ball.team:
		return
	var dir = (ball.global_position.direction_to(body.global_position)).normalized()

	var dealt_damage=damage
	
	var data_dict={"DAMAGE":dealt_damage,
		"ATTACKER":ball,
		"VICTIM":body,
		"KNOCKBACK":knockback,
		"DIRECTION":dir,
		"SELF_KNOCKBACK":self_knockback,
		"CRIT_CHANCE":crit_chance,
		"CRIT_MULTIPLIER":crit_multiplier,
		"TYPE":"WEAPON"}
	if hitstop_override !=-1:
		data_dict["HITSTOP_OVERRIDE"]=hitstop_override
		
	EventManager.hit.emit(data_dict)
	hit.emit()
	
