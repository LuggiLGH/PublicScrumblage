extends Label
@export var disable:bool=false
@export var health_component:HealthManager

func _enter_tree():
	if disable:
		return
	health_component.health_changed.connect(update_health)
	
func _ready():
	update_health(health_component.health)
	
func update_health(val):
	text=str(val)
