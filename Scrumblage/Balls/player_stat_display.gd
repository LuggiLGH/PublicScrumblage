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
@onready var overhealth: TextureProgressBar = $BattleBar/Healthbar/Overhealth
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
	health_manager.armor_changed.connect(_update_bar_color.unbind(1))
	health_manager.overhealth_changed.connect(_update_bar_color.unbind(1))
	hit_processor.set_immune.connect(_update_bar_color.unbind(1))

func update_resistance(value):
	status_displayer.update_wide("res://Assets/Shield.png",int((1-value)*100))

func update_dodge_rate(value):
	status_displayer.update_wide("res://Assets/Wing.png",int((value)*100))

func health_setted():
	var display_max = health_manager.max_health + max(health_manager.overhealth, 0.0)
	healthbar.max_value = display_max
	frailbar.max_value = display_max
	health_chaser.max_value = display_max
	overhealth.max_value = display_max
	health_chaser.value = display_max

func _update_bar_color():
	if hit_processor.immune:
		healthbar.tint_progress = Color("ced537ff")
	#elif health_manager.overhealth > 0:
		#healthbar.tint_progress = Color("2a8fff")
	#elif health_manager.armor > 0:
		#healthbar.tint_progress = Color("d96d30ff")
	else:
		healthbar.tint_progress = Color("00a569ff")

func health_changed(health):
	health_label.text = str(health)
	_update_bars(health)

func _update_bars(health: float):
	## max_value of healthbar
	## effectively where we sit at
	var current_size = health_manager.health + health_manager.overhealth
	## By dividing current size by max_health
	var scaled = current_size / health_manager.max_health
	
	var display_max = max(current_size,health_manager.max_health)
	
	healthbar.max_value = display_max
	frailbar.max_value = display_max
	health_chaser.max_value = display_max
	overhealth.max_value = display_max
	
	
	var overhealth_val = health_manager.overhealth
	
	var sub_frail = frail_amount
	var display_overhealth = overhealth_val
	var display_health = health_manager.health
	
	if sub_frail>0.0:
		## Lower overhealth by frail value
		## If it's positive, then we ussed up subfrail
		## If negative, we have leftovers
		display_overhealth -= sub_frail
		if display_overhealth>0:
			sub_frail=0.0
		else:
			sub_frail=abs(display_overhealth)
			display_overhealth=0.0
	
	if sub_frail>0.0:
		display_health-=sub_frail
	
	overhealth.value = health + display_overhealth
	healthbar.value = display_health
	
	frailbar.value = health + overhealth_val


func meter_change(value):
	meterbar.value = value

func _process(_delta):
	var target = overhealth.value if health_manager.overhealth > 0.0 else healthbar.value
	health_chaser.value = max(target, health_chaser.value - 0.15)

func status_visual(callable_str, value):
	Callable(self, callable_str).call(value)

## EVERYTHING UNDER HERE IS SPECIFIC SPECIAL VISUAL EFFECTS FOR STATUS
func purple_bar(value):
	if value == -1:
		frail_amount = 0.0
	else:
		frail_amount = value
	if health_manager:
		_update_bars(health_manager.health)
