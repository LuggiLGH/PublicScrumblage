extends BehaviourScript

@onready var rotater = $"../Rotater"
@onready var lazer_line = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon/Lazer"

@export var max_length: float = 1600.0

var cd = 0.0

func _ready():
	super()
	lazer_line.detected.connect(piece_check)
	

func piece_check(body):
	if spawn_list.has(body):
		body.behaviour_script.lazer_fill()

var vol=1
var hand_base_damage=2
func set_active(truefalse):
	lazer_line.lazer_active = truefalse
	if truefalse==true:
		SoundQueue.play("res://Balls/Fighters/Aonani/zap-frozentime.wav",1,vol)
	if $AI:
		$AI.active=truefalse
	if truefalse:
		rotater.adjust_a_velocity(2.2)
		#sc.set_base_stat("HitboxDamager2.damage", hand_base_damage+1)
		sc.set_base_stat("Rotater.rotation_rate", 0.5)
		sc.set_base_stat("Rotater.normalizer_rate", 0.55)
		sc.set_base_stat("Rotater2.rotation_rate", 9.3)
		sc.set_base_stat("Ball.velocity", 50.0)
		sc.set_base_stat("Ball.bounce_speed_boost", 10.0)
	else:
		#sc.set_base_stat("HitboxDamager2.damage", hand_base_damage)
		sc.set_base_stat("Rotater.rotation_rate", 2)
		sc.set_base_stat("Rotater.normalizer_rate", 6)
		sc.set_base_stat("Rotater2.rotation_rate", 5)
		sc.set_base_stat("Ball.velocity", 220.0)
		sc.set_base_stat("Ball.bounce_speed_boost", 200.0)


var piece_resource = preload("uid://605o8hh86qpb")

@onready var meter_manager = $"../MeterManager"
@onready var default: Node2D = $"../Visuals/Default"

var m_rate = 6
var shoot_cd=5.25
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	
	meter_manager.gain_meter(m_rate*delta)
	
	if !lazer_line.lazer_active:
		cd += delta
		if cd > shoot_cd:
			set_active(true)
			default.set_visual("Lazer")
			
	else:
		cd -= delta * 1.85
		if cd <= 0.0:
			set_active(false)
			default.set_visual("Default")
	
	if meter_manager.is_full():
		spawnthing()
	

func spawnthing():
	meter_manager.clear_meter()
	var clone: BallBodyBase = spawn_thing(piece_resource)
	
	clone.prefreeze_l_velocity = ball.get_velocity().normalized()
	
	
	await clone.ready
	clone.get_node("TurretScript").base_script = self
	
	clone.set_velocity(Global.get_random_direction())
