extends Node
class_name HitboxDamager
@onready var hitbox:Hitbox = get_parent()
@export var ball:BallBodyBase
@export var damage:float=3.0
@export_enum("DIRECTION_BASED","VELOCITY_BASED") var knockback_logic = "DIRECTION_BASED"
@export var knockback:float=120

@export_range(0,1) var directional_strength:float = 1.0
@export var self_knockback:float=75
@export var crit_chance:float=0.065
@export var crit_multiplier:float=2.0
@export var hitstop_override:float=-1.0

@export var hurt_sfx:String="res://Sounds/hurt_sfx.wav"
@export var mute_numbers:bool=false
var stat_controller:StatController

@export var stat_name:String="HitboxDamager"
@export var direct_hit_default:bool=true
signal hit
signal crit


@export_category("Extra")
@export var attacker_export:BallBodyBase=null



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
	
	if body.team==ball.team or direct_hit_default==false:
		return
	var dir 
	
	if knockback_logic=="DIRECTION_BASED":
		dir = (ball.global_position.direction_to(body.global_position)).normalized()
	elif knockback_logic=="VELOCITY_BASED":

		dir = ball.get_velocity().normalized()

	var dealt_damage=damage
	
	var attacker = ball
	if attacker_export!=null:
		attacker=attacker_export
	var data_dict={"DAMAGE":dealt_damage,
		"ATTACKER":attacker,
		"VICTIM":body,
		"KNOCKBACK":knockback,
		"DIRECTION":dir,
		"DIR_STRENGTH":directional_strength,
		"SELF_KNOCKBACK":self_knockback,
		"CRIT_CHANCE":crit_chance,
		"CRIT_MULTIPLIER":crit_multiplier,
		"TYPE":hitbox.type,
		"ID":hitbox.id,
		"SFX":hurt_sfx,
		"MUTE":mute_numbers}
	if hitstop_override !=-1:
		data_dict["HITSTOP_OVERRIDE"]=hitstop_override
	#print(data_dict)
	EventManager.hit.emit(data_dict)

	hit.emit()
	
