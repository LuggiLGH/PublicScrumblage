extends Node
class_name HitboxDamager
@onready var hitbox:Hitbox = get_parent()
@export var ball:BallBodyBase
@export var damage:int=3.0
@export var knockback:float=70
@export var self_knockback:float=35
@export var crit_chance:float=0.065
@export var crit_multiplier:float=2.0
@export var hitstop_override:float=-1.0
var stat_controller:StatController

signal hit
signal crit


func _ready():
	hitbox.hit_ball.connect(direct_hit)
	stat_controller=ball.stat_controller
	stat_controller.stat_changed.connect(update_stats)
	stat_controller.set_base_stat("HitboxDamager.damage",damage)
	stat_controller.set_base_stat("HitboxDamager.knockback",knockback)
	stat_controller.set_base_stat("HitboxDamager.self_knockback",self_knockback)
	stat_controller.set_base_stat("HitboxDamager.crit_chance",crit_chance)
	stat_controller.set_base_stat("HitboxDamager.crit_multiplier",crit_multiplier)
	stat_controller.set_base_stat("HitboxDamager.hitstop_override",hitstop_override)


func update_stats(stat_name,new_val):
	match stat_name:
		"HitboxDamager.damage":
			damage=new_val
		"HitboxDamager.knockback":
			knockback=new_val
		"HitboxDamager.self_knockback":
			self_knockback=new_val
		"HitboxDamager.crit_chance":
			crit_chance=new_val
		"HitboxDamager.crit_multiplier":
			crit_multiplier=new_val
		"HitboxDamager.hitstop_override":
			hitstop_override=new_val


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
		"TYPE":hitbox.type,
		"ID":hitbox.id}
	if hitstop_override !=-1:
		data_dict["HITSTOP_OVERRIDE"]=hitstop_override
		
	EventManager.hit.emit(data_dict)
	hit.emit()
	
