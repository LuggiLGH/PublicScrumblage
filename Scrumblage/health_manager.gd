extends Node2D
class_name HealthManager
@onready var ball=get_parent()
@export var hitprocessor:Node
@export var health:int=100

signal health_lost
signal health_changed
signal zero_health

	
func _ready():
	health_changed.emit(health)
	health_changed.connect(check_dead)
	
	hitprocessor.damaged.connect(hurt)
	
func hurt(dmg,critted):
	health=max(health-dmg,0)
	health_lost.emit(health)
	health_changed.emit(health)



	
	
func check_dead(health):
	if health<=0:
		ball.defeated.emit()
