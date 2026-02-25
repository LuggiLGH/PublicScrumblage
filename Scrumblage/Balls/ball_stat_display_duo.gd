extends Control
@export var health_manager_1:HealthManager
@export var health_manager_2:HealthManager
@export var meter_manager:MeterManager
@export var healthbar_1:Node
@export var healthbar_2:Node
@export var meterbar:Node

@export var health_label_1:Node
@export var health_label_2:Node
@export var health_chaser_1:TextureProgressBar
@export var health_chaser_2:TextureProgressBar



func _enter_tree():
	add_to_group("BStats")
	meter_manager.meter_change.connect(meter_change)
	health_manager_1.health_changed.connect(health_changed_1)
	health_manager_2.health_changed.connect(health_changed_2)
	

func health_changed_1(health):
	healthbar_1.value=health
	health_label_1.text=str(health)
	
func health_changed_2(health):
	healthbar_2.value=health
	health_label_2.text=str(health)
	
	
func meter_change(value):
	meterbar.value=value


func _process(delta):
	health_chaser_1.value=max(healthbar_1.value,health_chaser_1.value-0.15)
	health_chaser_2.value=max(healthbar_2.value,health_chaser_2.value-0.15)
	
	
	
