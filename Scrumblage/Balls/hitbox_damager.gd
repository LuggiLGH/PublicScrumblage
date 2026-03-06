extends Node
class_name HitboxDamager
@onready var hitbox:Hitbox = get_parent()
@export var ball:BallBodyBase
@export var damage:int=3.0
@export var knockback:float=120
@export var self_knockback:float=75
@export var crit_chance:float=0.065
@export var crit_multiplier:float=2.0
@export var hitstop_override:float=-1.0

@export var hurt_sfx:String="res://Sounds/hurt_sfx.wav"
var stat_controller:StatController

@export var stat_name:String="HitboxDamager"
@export var dhit_default:bool=true
signal hit
signal crit


func _ready():
	hitbox.hit_ball.connect(direct_hit)
	if ball!=null:
		stat_controller=ball.stat_controller
		stat_controller.stat_changed.connect(update_stats)
		stat_controller.set_base_stat(stat_name+".damage",damage)
		stat_controller.set_base_stat(stat_name+".knockback",knockback)
		stat_controller.set_base_stat(stat_name+".self_knockback",self_knockback)
		stat_controller.set_base_stat(stat_name+".crit_chance",crit_chance)
		stat_controller.set_base_stat(stat_name+".crit_multiplier",crit_multiplier)
		stat_controller.set_base_stat(stat_name+".hitstop_override",hitstop_override)


func update_stats(stat_id,new_val):
	if stat_id==stat_name+".damage":
		damage=new_val
	elif stat_id==stat_name+".knockback":
		knockback=new_val
	elif stat_id==stat_name+".self_knockback":
		self_knockback=new_val
	elif stat_id==stat_name+".crit_chance":
		crit_chance=new_val
	elif stat_id==stat_name+".crit_multiplier":
		crit_multiplier=new_val
	elif stat_id==stat_name+".hitstop_override":
		hitstop_override=new_val


func direct_hit(body:BallBodyBase):
	if body.team==ball.team or dhit_default==false:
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
		"TYPE":hitbox.type,
		"ID":hitbox.id,
		"SFX":hurt_sfx}
	if hitstop_override !=-1:
		data_dict["HITSTOP_OVERRIDE"]=hitstop_override
		
	EventManager.hit.emit(data_dict)

	hit.emit()
	
