## Main node that manages ui

extends Control
@onready var ball:BallBodyBase = $"../.."
@onready var hit_processor:HitProcessor=$"../../HitProcessor"
@onready var health_manager:HealthManager=$"../../HealthManager"
@onready var meter_manager:MeterManager=$"../../MeterManager"

@onready var healthbar:Node = $BattleBar/Healthbar/Healthbar
@onready var frailbar:Node = $BattleBar/Healthbar/Healthbar/Frail
@export var meterbar:Node

@export var health_label:Node
@export var health_chaser:TextureProgressBar
@onready var status_displayer: Control = $BattleBar/StatusDisplayer

signal max_health

func _ready():
	add_to_group("BStats")
	if !health_manager:
		return
	meter_manager.meter_change.connect(meter_change)
	health_manager.health_changed.connect(health_changed)
	health_manager.health_setted.connect(health_setted)
	hit_processor.set_immune.connect(immune_set)
	health_manager.hitprocessor.set_damage_scale.connect(update_resistance)
	ball.set_dodge_rate.connect(update_dodge_rate)

func update_resistance(value):
	status_displayer.update_wide("res://Assets/Shield.png",int((1-value)*100))

func update_dodge_rate(value):
	status_displayer.update_wide("res://Assets/Wing.png",int((value)*100))

func health_setted():
	healthbar.max_value=health_manager.max_health
	frailbar.max_value=health_manager.max_health
	health_chaser.max_value=health_manager.max_health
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


func _process(_delta):
	health_chaser.value=max(healthbar.value,health_chaser.value-0.15)
	
func status_visual(callable_str,value):
	Callable(self,callable_str).call(value)
	
	
##EVERYTHING UNDER HERE IS SPECIFIV SPECIAL VISUAL EFFECTS FOR STATUS
@onready var frail = $BattleBar/Healthbar/Healthbar/Frail

func purple_bar(value):
	if value == -1:
		frail.value=0.0
	else:
		frail.value=min(value,healthbar.value)
		

	
