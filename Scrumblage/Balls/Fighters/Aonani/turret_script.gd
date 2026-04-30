extends BehaviourScript

@onready var rotater = $"../Rotater"

@export var max_length: float = 1500.0

var battery = 0.0
var max_battery = 2
var laser_active = false

var base_script


func _ready():
	super()
	

func lazer_fill():
	battery = max_battery
	set_lazer(true)

@onready var lazer: Line2D = $"../Rotater/WeaponHolder/Lazer"

func set_lazer(truefalse):
	lazer.lazer_active=true


func _process(delta):
	if HitstopManager.hitstopped:
		return
	
	if battery > 0.0:
		lazer.lazer_width = dynamic_width()
		battery -= delta
		if battery <= 0.0:
			lazer.lazer_active=false


	
func dynamic_width():
	return 55*pow(battery/max_battery,1.8) 
