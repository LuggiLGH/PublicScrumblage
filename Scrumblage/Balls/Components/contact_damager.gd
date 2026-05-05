## Script to deal  contact damage

extends Node
@export var enabled=true
@export var ball:BallBodyBase
## How long to wait before retriggering damage
## Set low since physics based collisions should ideally damage every bounce
@export var tick_wait:float=0.1

@export_category("Damage Data")
@export var id:String = ""
@export var contact_damage:float=1
@export var knockback:float=1.0
@export var self_knockback:float=1.0
@export var crit_chance:float=0.0
@export var crit_multiplier:float=2.0
@export var hitstop_override:float=-1.0

@export var hurt_sfx:String="res://Sounds/hurt_sfx.wav"
var ignore_list=[]
var ignore_tick={}

@export_category("Extra")
## In case our attacker isn't the direct ball parent
@export var attacker_export:BallBodyBase=null

var stat_controller:StatController

## Connect to ball's bounces to deal damage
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
	if ignore_list.has(body) or !enabled or ignore_tick.get(body,0.0)>0.0:
		return
	if body.dodges(ball):
		ignore_tick[body]=0.01
		return
	ignore_tick[body]=tick_wait
	var dir = (ball.global_position.direction_to(body.global_position)).normalized()
	var dealt_damage=contact_damage
	var attacker = ball
	if attacker_export!=null:
		attacker=attacker_export
	var data_dict={"DAMAGE":dealt_damage,
		"ATTACKER":attacker,
		"VICTIM":body,
		"KNOCKBACK":knockback,
		"DIRECTION":dir,
		"SELF_KNOCKBACK":self_knockback,
		"CRIT_CHANCE":crit_chance,
		"CRIT_MULTIPLIER":crit_multiplier,
		"TYPE":["CONTACT"],
		"SFX":hurt_sfx,
		"ID":id}
	if hitstop_override !=-1:
		data_dict["HITSTOP_OVERRIDE"]=hitstop_override
	await get_tree().physics_frame
	EventManager.hit.emit(data_dict)
	

func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	for i in ignore_tick.keys():
		ignore_tick[i]=ignore_tick[i]-delta
		if ignore_tick[i]<=0:
			ignore_tick.erase(i)
			
