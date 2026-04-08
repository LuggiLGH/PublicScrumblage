extends Label
@export var disable:bool=false
@export var health_component:HealthManager
var hit_processor:HitProcessor

func _enter_tree():
	if health_component==null:
		queue_free()
		return
	if disable:
		return
	health_component.health_changed.connect(update_health)
	hit_processor=health_component.hitprocessor
	hit_processor.set_immune.connect(immune_set)

func immune_set(truefalse):
	visible=!truefalse

func _ready():
	
	if health_component==null:
		return
	update_health(health_component.health)
	
func update_health(val):
	if val>=1 or val==0:
		val=int(floor(val))
	else:
		val = floor(val*10.0)/10.0
	text=str(val)
