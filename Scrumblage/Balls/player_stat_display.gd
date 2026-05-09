## Main node that manages ui
extends Control
@onready var ball:BallBodyBase = $"../.."
@onready var hit_processor:HitProcessor=$"../../HitProcessor"
@onready var health_manager:HealthManager=$"../../HealthManager"
@onready var meter_manager:MeterManager=$"../../MeterManager"
@onready var healthbar:Node = $BattleBar/Healthbar/Healthbar
@onready var frailbar:Node = $BattleBar/Healthbar/Frail
@export var meterbar:Node
@export var health_label:Node
@export var health_chaser:TextureProgressBar
@onready var status_displayer: Control = $BattleBar/StatusDisplayer

signal max_health
var frail_amount: float = 0.0

func _ready():
	add_to_group("BStats")
	if !health_manager:
		return
	meter_manager.meter_change.connect(meter_change)
	health_manager.health_changed.connect(health_changed)
	health_manager.health_setted.connect(health_setted)
	health_manager.hitprocessor.set_damage_scale.connect(update_resistance)
	ball.set_dodge_rate.connect(update_dodge_rate)
	
	health_manager.overhealth_changed.connect(_update_bar_color.unbind(1))
	hit_processor.set_immune.connect(_update_bar_color.unbind(1))

func update_resistance(value):
	status_displayer.update_wide("res://Assets/Shield.png",int((1-value)*100))

func update_dodge_rate(value):
	status_displayer.update_wide("res://Assets/Wing.png",int((value)*100))

func health_setted():
	healthbar.max_value = health_manager.max_health
	frailbar.max_value = health_manager.max_health
	health_chaser.max_value = health_manager.max_health
	health_chaser.value = health_manager.max_health

func _update_bar_color():
	if hit_processor.immune:
		healthbar.tint_progress = Color("bda926ff")
	elif health_manager.overhealth > 0:
		healthbar.tint_progress = Color("2a8fff")
		
	else:
		healthbar.tint_progress = Color("00b88a")



func health_changed(health):
	health_label.text = str(health)
	_update_bars(health)

func _update_bars(health: float):
	# Frailbar always equals current health (drawn behind healthbar)
	frailbar.value = health
	# Healthbar is visually reduced by frail_amount, floored at 0
	var frail_sub = frail_amount
	if health_manager.overhealth>0.0:
		frail_sub=0.0
	healthbar.value = max(health - frail_sub, 0.0)

func meter_change(value):
	meterbar.value = value

func _process(_delta):
	health_chaser.value = max(healthbar.value, health_chaser.value - 0.15)

func status_visual(callable_str, value):
	Callable(self, callable_str).call(value)


## EVERYTHING UNDER HERE IS SPECIFIC SPECIAL VISUAL EFFECTS FOR STATUS


func purple_bar(value):
	if value == -1:
		frail_amount = 0.0
	else:
		frail_amount = value
	# Refresh bars with current health
	if health_manager:
		_update_bars(health_manager.health)
