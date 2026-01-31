extends Node2D
class_name HealthManager
@export var health:int=100

signal health_lost
signal health_changed
signal zero_health

	
func _ready():
	health_changed.emit(health)
	
func hurt(dmg,critted):
	health=max(health-dmg,0)
	health_lost.emit(health)
	health_changed.emit(health)
	SoundQueue.play("res://Sounds/damage-minecraft-sound-fx.wav",1,0.7)
