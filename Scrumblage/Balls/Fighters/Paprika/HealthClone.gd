extends Label
@export var disable:bool=false
@export var health_component:HealthManager
var hit_processor:HitProcessor

func _enter_tree():
	if disable:
		return
	health_component.health_changed.connect(update_health)
	hit_processor=health_component.hitprocessor
	hit_processor.set_immune.connect(immune_set)

func immune_set(truefalse):
	visible=!truefalse

func _ready():
	update_health(health_component.health)
	
func update_health(val):
	text=str(val)
