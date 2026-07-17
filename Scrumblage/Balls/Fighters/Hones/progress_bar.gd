extends TextureProgressBar
@onready var control: Control = $"../Control"
@onready var warp_check_timer: Timer = $"../../../../../HonesScript/warpCheckTimer"
@onready var aggro_timer: Timer = $"../../../../../HonesScript/aggroTimer"
@onready var hones_script: Node = $"../../../../../HonesScript"
@onready var meter_manager: MeterManager = $"../../../../../MeterManager"

@onready var tooth_full: Sprite2D = $"../Control/ToothFull"
@onready var cpu_particles_2d: CPUParticles2D = $"../Control/CPUParticles2D"


const UI_TOOTH_EMPTY = preload("uid://dgwoqivlalqn2")
const UI_TOOTH = preload("uid://ddo4uiwafpk68")

var can_warp : bool = false

func _ready() -> void:
	warp_check_timer.timeout.connect(make_tooth_appear)
	hones_script.critController.connect(tooth_appearance)
	tooth_full.visible = false

func make_tooth_appear():
	if can_warp:
		tooth_full.visible = true
		cpu_particles_2d.emitting = true
	else:
		tooth_full.visible = false
		cpu_particles_2d.emitting = false

func tooth_appearance(newbool : bool):
	if !newbool:
		tooth_full.visible = false
		cpu_particles_2d.emitting = false
	else:
		tooth_full.visible = true
		cpu_particles_2d.emitting = true

func _process(delta: float) -> void:
	if !warp_check_timer:
		return
	var fill_ratio = 1.0 - (warp_check_timer.time_left / warp_check_timer.wait_time)
	
	value = fill_ratio * max_value
	
	#if meter_manager.meter < 25:
		#texture_progress = UI_TOOTH_EMPTY
		#can_warp = false
	#else:
		#can_warp = true
		#texture_progress = UI_TOOTH
