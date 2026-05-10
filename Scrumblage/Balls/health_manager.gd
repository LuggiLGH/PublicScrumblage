## Tracks and manages health
## Balls without this component won't die, can still "get hit" though

extends Node2D
class_name HealthManager
@onready var ball=get_parent()

@export var hitprocessor:HitProcessor

## If disabled, won't emit to destroy ball when health == 0
@export var defeat_when_0:bool=true

var health:int=100
## Set max health
@export var max_health:float=100
@export var overhealth:float=0.0
@export var armor:int=0

var stat_name:String="HealthManager"

signal health_lost
signal health_changed
signal zero_health
signal set_enable
signal damaged
signal health_setted
signal overhealth_changed 
signal armor_changed
var stat_controller:StatController


func set_armor(val):
	stat_controller.set_base_stat(stat_name+".armor",val)
	
func set_overhealth(val):
	stat_controller.set_base_stat(stat_name+".overhealth",val)
	
func _ready():
	health=max_health
	stat_controller=ball.stat_controller
	await get_tree().process_frame
	health_changed.emit(health)
	health_changed.connect(check_dead)
	health_setted.emit()
	hitprocessor.damaged.connect(hurt)
	stat_controller.stat_changed.connect(update_stats)
	stat_controller.set_base_stat(stat_name+".health",health)
	stat_controller.set_base_stat(stat_name+".max_health",max_health)
	stat_controller.set_base_stat(stat_name+".overhealth",overhealth)
	stat_controller.set_base_stat(stat_name+".armor",armor)
	
	EventManager.round_end.connect(decay_destruct)

var decay_val=0

## Called during overtime, health will tick down slow, then fast
func decay_destruct():
	decay_val+=1
	var group_nodes = get_tree().get_nodes_in_group("Main")
	var check_array = []
	for i in group_nodes:
		if i.team!=ball.team:
			check_array.append(i)
	if check_array.size()<=0:
		return
	await get_tree().create_timer(max(0.05,0.25-decay_val*0.0075)).timeout
	update_health(health-1)
	decay_destruct()
	
func update_stats(stat,new_val):
	if stat_name+".health"==stat:
		health=min(new_val,max_health)
		health_lost.emit(health)
		health_changed.emit(health)
	elif stat_name+".max_health"==stat:
		max_health=new_val
	elif stat_name+".overhealth"==stat:
		overhealth=new_val
		overhealth_changed.emit(overhealth)
	elif stat_name+".armor"==stat:
		armor=new_val
		armor_changed.emit(armor)

func hurt(dmg, critted):
	if !EventManager.round_ongoing:
		return
	
	if overhealth > 0:
		var overflow = dmg - overhealth
		stat_controller.set_base_stat(stat_name + ".overhealth", max(overhealth - dmg, 0))
		if overflow > 0:
			stat_controller.set_base_stat(stat_name + ".health", max(health - overflow, 0))
	elif armor > 0:
		stat_controller.set_base_stat(stat_name + ".armor", max(armor - 1, 0))
	
	else:
		stat_controller.set_base_stat(stat_name + ".health", max(health - dmg, 0))
	
	damaged.emit(dmg)
	health_lost.emit(health)
	health_changed.emit(health)

func set_max_health(val):
	max_health=val
	health_setted.emit()

func update_health(val):
	stat_controller.set_base_stat(stat_name+".health",val)
	

func increase_health(val):
	stat_controller.set_base_stat(stat_name+".health",health+val)

func decrease_health(val):
	stat_controller.set_base_stat(stat_name+".health",health-val)
	
## Check if we have died
func check_dead(health):
	if health<=0:
		if defeat_when_0==true:
			if !special_dead and ball.is_in_group("Main") and EventManager.round_time>0:
				special_dead=true
				ball.pre_defeated.emit()
				EventManager.shake.emit(1)
				EventManager.special_move(ball,null,"res://Sounds/death_boom.mp3")
				await HitstopManager.resume
			ball.defeated.emit()
		zero_health.emit()
			
var special_dead = false
