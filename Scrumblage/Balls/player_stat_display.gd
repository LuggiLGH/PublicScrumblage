extends Control
@export var health_manager:HealthManager
@export var meter_manager:MeterManager
@export var healthbar:Node
@export var meterbar:Node

@export var health_label:Node
@export var health_chaser:TextureProgressBar



func _enter_tree():
	add_to_group("BStats")
	meter_manager.meter_change.connect(meter_change)
	health_manager.health_changed.connect(health_changed)
	

func health_changed(health):
	healthbar.value=health
	health_label.text=str(health)
	
	
func meter_change(value):
	meterbar.value=value


func _process(delta):
	health_chaser.value=max(healthbar.value,health_chaser.value-0.15)
	
	
	
