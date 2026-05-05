extends BehaviourScript
@onready var counter_arms: Sprite2D = $"../CounterArms"
@onready var meter_manager: MeterManager = $"../MeterManager"

var countering=false

var bonus_reduction=0.85
var bonus_damage=5
var bonus_speed = 1000
var bonus_norm = 20
@onready var after_imager: Node = $AfterImager
@onready var boom: AnimationPlayer = $"../Boom/AnimationPlayer"
@onready var danger_zone: Hitbox = $"../DangerZone"


func _ready():
	super()
	counter_arms.visible=false
	$CounterLooper.trigger.connect(counter)

func hit_process(data):
	var nd = data["NEGATED_DMG"]
	var dmg = data["DAMAGE"]
	var victim = data["VICTIM"]
	var attacker = data["ATTACKER"]
	if victim==ball:
		var scaler = 1.5
		if countering:
			scaler = 4.5
		meter_manager.gain_meter((nd+dmg)*scaler)
		
		if meter_manager.is_full():
			danger_zone.detect_tick()
			boom.play("Boom",0)
			meter_manager.set_meter(75)
	#elif attacker==ball:
		#
		#meter_manager.lose_meter(dmg*3)

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	if meter_manager.scale_value()>0.3:
		after_imager.active=true
		after_imager.delay =(0.3-0.3*pow(meter_manager.scale_value(),0.4))
	else:
		
		after_imager.active=false
	sc.set_base_stat("ContactDamager.contact_damage",3+bonus_damage*(meter_manager.scale_value()))
	if !countering:
		sc.set_base_stat("Ball.velocity",600 + bonus_speed*meter_manager.scale_value())
		sc.set_base_stat("Ball.normalizer_speed_up",28 + bonus_norm*meter_manager.scale_value())
		sc.set_base_stat("HitProcessor.damage_scale",1-bonus_reduction*meter_manager.scale_value())
		
		meter_manager.set_meter( lerpf(meter_manager.meter,0.0,0.25*delta))

func counter():
	if !Global.can_act(ball) or countering:
		return
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
	ball.set_velocity(dir*(ball.get_velocity().length()))
	sc.set_base_stat("Ball.velocity",600)
	sc.add_modifier("HitProcessor.crit_immune",2,true,"DaveCounter")
	sc.add_modifier("Ball.velocity",1,0.25,"DaveCounter")
	sc.add_modifier("ContactDamager.enabled",2,false,"DaveCounter")
	
	sc.add_modifier("HitProcessor.damage_scale",2,0.01,"DaveCounter")
	countering=true
	#sc.add_modifier("Ball.linear_velocity",1,0.35,"VeeCountering")
	counter_arms.visible=true
	await delay(0.75+4*pow(randf(),2))
	uncounter()
	
func uncounter():
	if countering==true:
		sc.remove_modifier("DaveCounter")
		counter_arms.visible=false
		countering=false
		#sc.remove_modifier("VeeCountering")
