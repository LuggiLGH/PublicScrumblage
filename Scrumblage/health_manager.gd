extends Node2D
class_name HealthManager
@onready var ball=get_parent()
@export var hitprocessor:Node
@export var health:int=100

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
	
func update_stats(stat_name,new_val):
	match stat_name:
		"HealthManager.health":
			health=new_val
			health_lost.emit(health)
			health_changed.emit(health)
		
func hurt(dmg,critted):
	stat_controller.set_base_stat("HealthManager.health",max(health-dmg,0))
	health_lost.emit(health)
	health_changed.emit(health)

func set_health(val):
	stat_controller.set_base_stat("HealthManager.health",val)
	
	
func increase_health(val):
	
	stat_controller.set_base_stat("HealthManager.health",min(health+val))
	
	
func check_dead(health):
	if health<=0:
		ball.defeated.emit()
