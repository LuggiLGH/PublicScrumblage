extends Control
@onready var hit_processor:HitProcessor=$"../../HitProcessor"
@onready var health_manager:HealthManager=$"../../HealthManager"
@onready var meter_manager:MeterManager=$"../../MeterManager"

@export var healthbar:Node
@export var meterbar:Node

@export var health_label:Node
@export var health_chaser:TextureProgressBar

signal max_health

func _ready():
	add_to_group("BStats")
	meter_manager.meter_change.connect(meter_change)
	health_manager.health_changed.connect(health_changed)
	hit_processor.set_immune.connect(immune_set)
	
	healthbar.max_value=health_manager.max_health
	health_chaser.max_value=health_manager.max_health
	
	healthbar.value=health_manager.max_health
	health_chaser.value=health_manager.max_health


func immune_set(truefalse:bool):
	if truefalse:
		healthbar.tint_progress=Color("bda926ff")
	
	else:
		healthbar.tint_progress=Color("00b88a")

func health_changed(health):
	healthbar.value=health
	health_label.text=str(health)
	
	
func meter_change(value):
	meterbar.value=value


func _process(delta):
	health_chaser.value=max(healthbar.value,health_chaser.value-0.15)
	
	
	
