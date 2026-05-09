extends Label
@export var disable:bool=false
@export var health_component:HealthManager
var hit_processor:HitProcessor
const OUTLINE_FONT = preload("uid://cup76ope8qaow")
const OVERHEALTHFONT = preload("uid://dsnvdmonkoeq8")
const OUTLINE_INVERT_FONT = preload("uid://bqldsemudjwcs")

func update_font():
	if health_component.armor>0:
		label_settings=OUTLINE_INVERT_FONT
		return
	if health_component.overhealth>0.0:
		label_settings=OVERHEALTHFONT
		return
	label_settings = OUTLINE_FONT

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
	if truefalse:
		return


func _ready():
	if health_component==null:
		return
	health_component.overhealth_changed.connect(update_font)
	update_health(health_component.health)
	
func update_health(val):
	if val>=1 or val==0:
		val=int(floor(val))
	else:
		val = floor(val*10.0)/10.0
	text=str(val)
