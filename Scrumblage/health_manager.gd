extends Node2D
class_name HealthManager
@onready var ball=get_parent()
@export var defeat_when_0:bool=true
@export var hitprocessor:Node
@export var health:int=100
@export var max_health:int=100
signal health_lost
signal health_changed
signal zero_health
signal set_enable
var stat_controller:StatController

	
func _ready():
	health_changed.emit(health)
	health_changed.connect(check_dead)
	
	hitprocessor.damaged.connect(hurt)
	stat_controller=ball.stat_controller
	stat_controller.stat_changed.connect(update_stats)
	stat_controller.set_base_stat("HealthManager.health",health)
	stat_controller.set_base_stat("HealthManager.max_health",max_health)
	
	EventManager.round_end.connect(decay_destruct)

func decay_destruct():
	var group_nodes = get_tree().get_nodes_in_group("Main")
	var check_array = []
	for i in group_nodes:
		if i.team!=ball.team:
			check_array.append(i)
	if check_array.size()<=0:
		return
	await get_tree().create_timer(0.03).timeout
	set_health(health-1)
	decay_destruct()
		

func update_stats(stat_name,new_val):
	match stat_name:
		"HealthManager.health":
			health=min(new_val,max_health)
			health_lost.emit(health)
			health_changed.emit(health)
		"HealthManager.max_health":
			max_health=new_val
		
func hurt(dmg,critted):
	stat_controller.set_base_stat("HealthManager.health",max(health-dmg,0))
	health_lost.emit(health)
	health_changed.emit(health)

func set_health(val):
	stat_controller.set_base_stat("HealthManager.health",val)
	
	
func increase_health(val):
	
	stat_controller.set_base_stat("HealthManager.health",health+val)


func decrease_health(val):
	stat_controller.set_base_stat("HealthManager.health",health-val)
	
	
func check_dead(health):
	if health<=0:
		if defeat_when_0==true:
			ball.defeated.emit()
		
		zero_health.emit()
			
