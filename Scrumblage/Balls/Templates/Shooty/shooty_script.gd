extends BehaviourScript
@onready var rotater: Rotater = $"../Rotater"
var bullet_res = preload("res://Balls/Templates/Shooty/ShootyBullet.tscn")
@onready var looper: Node = $Looper
@onready var meter_autogain: Node = $MeterAutogain
@onready var meter_manager: MeterManager = $"../MeterManager"


func _ready():
	super()
	looper.trigger.connect(shoot)
	meter_autogain.meter_full.connect(level_up)

func level_up():
	shoot(true)
	meter_manager.clear_meter()

func shoot(special = false):
	SoundQueue.play("res://Sounds/layered-gunshot-7_A_minor.wav",1,0.7)
	var dir =Vector2.RIGHT.rotated(rotater.rotation)
	var newb = spawn_thing(bullet_res)
	newb.set_velocity(dir*1050)
	newb.global_position=$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".global_position
	
	if special:
		var script=newb.behaviour_script
		script.set_special()
