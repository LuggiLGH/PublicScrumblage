extends BehaviourScript
@onready var meter_manager = $"../MeterManager"
const BLACKPOOL = preload("uid://bwy8pgobgedg7")
@onready var detector = $"../Detector"

var duration:float=5

func _ready():
	super()
	void_duration.text=str(duration)
	

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var type=data["TYPE"]
	if type.has("STATUS_EFFECT"):
		return
		
	if victim==ball:
		meter_gain_rate=base_gain_rate
	elif attacker==ball:
		if victim.is_in_group("AntiInteract"):
			return
		
		#if victim.is_in_group("Main"):
			#meter_manager.gain_meter(15)
		#else:
			#meter_manager.gain_meter(15*Global.ALT_SCALE)
			
		
		
func _process(delta):
	var check=false
	for i in detector.get_overlapping_areas():
		if i.is_in_group("BlackPool"):
			check=true
	
	if !hidden:
		
		sc.set_base_stat("Ball.velocity",lerp(ball.velocity*1.0,500.0,delta*3))
		print(lerp(ball.velocity*1.0,500.0,delta*2))
	hide(check)

var hidden=false
func hide(truefalse:bool):
	if hidden==truefalse:
		return
	
	hidden=truefalse
	
	sc.set_base_stat("HitProcessor.immune",hidden)
	if hidden:
		#ball.add_to_group("Invisible")
		SoundQueue.play("res://Sounds/fast-dark-woosh.wav",0.85+randf()*0.3,0.3)
		sc.set_base_stat("Ball.velocity",1000)
		sc.set_base_stat("Ball.normalizer_rate",999)
		ball.set_velocity(ball.get_velocity().normalized()*250)
	else:
		
		#ball.remove_from_group("Invisible")
		sc.set_base_stat("Ball.normalizer_rate",10)
		ball.set_velocity(ball.get_velocity().normalized()*650)
	
	$"../Visuals".visible=!truefalse
	ball.set_collision_mask_value(5,!truefalse)
	
	ball.set_collision_layer_value(5,!truefalse)
	ball.set_collision_layer_value(6,!truefalse)
	ball.set_collision_layer_value(7,!truefalse)
	
@onready var build_rate = $"../StatsUI/BallStatDisplay/BattleBar/BuildRate"

var meter_gain_rate =7.5
var base_gain_rate=meter_gain_rate
func _physics_process(delta):
	build_rate.text = str(int(meter_gain_rate*10)/10.0)+" meter/s"
	if HitstopManager.hitstopped:
		return
	
	meter_gain_rate+=3*delta
	
	meter_manager.gain_meter(meter_gain_rate*delta)
	
	if meter_manager.is_full():
		meter_manager.clear_meter()
		create_pool()
		
@onready var void_duration = $"../StatsUI/BallStatDisplay/BattleBar/Duration"


func create_pool():
	meter_gain_rate=base_gain_rate
	
	SoundQueue.play("res://Sounds/dark-techno-fx-dark-shot.wav",1,0.65)
	var new_pool = BLACKPOOL.instantiate()
	ball.get_parent().add_child(new_pool)
	new_pool.global_position=ball.global_position
	new_pool.ball=ball
	new_pool.duration = duration
	ball.tree_exiting.connect(new_pool.queue_free)
	duration+=2.5
	void_duration.text=str(duration)
