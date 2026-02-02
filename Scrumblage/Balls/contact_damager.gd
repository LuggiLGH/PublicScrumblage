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

var stat_controller:StatController
func _enter_tree():
	ball.bounce_ball.connect(direct_hit)

func _ready():
	stat_controller=ball.stat_controller
	stat_controller.stat_changed.connect(update_stats)
	stat_controller.set_base_stat("ContactDamager.enabled",enabled)
	stat_controller.set_base_stat("ContactDamager.contact_damage",contact_damage)
	stat_controller.set_base_stat("ContactDamager.knockback",knockback)
	stat_controller.set_base_stat("ContactDamager.self_knockback",self_knockback)
	stat_controller.set_base_stat("ContactDamager.crit_chance",crit_chance)
	stat_controller.set_base_stat("ContactDamager.crit_multiplier",crit_multiplier)
	stat_controller.set_base_stat("ContactDamager.hitstop_override",hitstop_override)
	
func update_stats(stat_name,new_val):
	match stat_name:
		"ContactDamager.enabled":
			enabled=new_val
		"ContactDamager.contact_damage":
			contact_damage=new_val
		"ContactDamager.knockback":
			knockback=new_val
		"ContactDamager.self_knockback":
			self_knockback=new_val
		"ContactDamager.crit_chance":
			crit_chance=new_val
		"ContactDamager.crit_multiplier":
			crit_multiplier=new_val
		"ContactDamager.hitstop_override":
			hitstop_override=new_val
			
			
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
	
