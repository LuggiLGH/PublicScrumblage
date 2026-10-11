extends BehaviourScript
@onready var counter_arms: Sprite2D = $"../CounterArms"
@onready var meter_manager: MeterManager = $"../MeterManager"

var countering=false

var bonus_reduction=0.3
var bonus_damage=10.0
var bonus_speed = 1200
var bonus_norm = 100
@onready var after_imager: Node = $AfterImager
@onready var boom: AnimationPlayer = $"../Boom/AnimationPlayer"
@onready var danger_zone: Hitbox = $"../DangerZone"


func _ready():
	super()
	if ball.skin=="Halloween":
		$"../StatsUI/BallStatDisplay/WinSpeech/WinBubble/Description".text = "Hey guys, I said that I would be back later."
	counter_arms.visible=false
	$CounterLooper.trigger.connect(counter)
	#ball.bounce.connect(shockwave)

func hit_process(data):
	var nd = data["NEGATED_DMG"]
	var dmg = data["DAMAGE"]
	var victim = data["VICTIM"]
	var attacker = data["ATTACKER"]
	var type = data["TYPE"]
	if type.has("STATUS_EFFECT"):
		return
	if victim==ball:
		var scaler = 1
		if countering:
			scaler = 4
			$"../CPUParticles2D".emitting=true
			SoundQueue.play("res://Balls/Fighters/Dave/skillCharged.wav",0.8+0.2*randf(),0.85)
		meter_manager.gain_meter((nd+dmg)*scaler)
		if meter_manager.is_full():
			SoundQueue.play("res://Balls/Fighters/Dave/Dave-Explosion-Extra-SFX.mp3")
			danger_zone.detect_tick()
			boom.play("Boom",0)
			boom.reset_section()
			meter_manager.set_meter(70)
			
	elif attacker==ball and data["ID"]=="CONTACT":
		meter_manager.lose_meter((max(0,dmg-3)*5))

var max_crit_chance=0.2
#func shockwave():
	#if countering:
		#return
	#print("SHOCKWAVE")
	#meter_manager.lose_meter(1)
	#%ShockRoot.scale = lerpf(0.75,1.5,meter_manager.scale_value()) * Vector2(1,1)
	#sc.set_base_stat("WaveDamage.damage",round(bonus_damage*meter_manager.scale_value()))
	#
	#%Shockwave.restart()
	#%Shockwave.emitting=true
	#%Shockwave.amount_ratio=meter_manager.scale_value()
	#%DangerZone2.ignore_tick={}
	#%DangerZone2.detect_tick()

func _physics_process(delta: float) -> void:
	#%Shockwave.amount_ratio = meter_manager.scale_value()
	if HitstopManager.hitstopped:
		return
	
	
	
	if meter_manager.scale_value()>0.3:
		after_imager.active=true
		after_imager.duration =(0.07+0.5*pow(meter_manager.scale_value(),1.2))
	else:
		after_imager.active=false
	$CounterLooper.added_rand_time = lerpf(2,4,meter_manager.scale_value())
	$CounterLooper.delay_time = lerpf(2,4,meter_manager.scale_value())
	sc.set_base_stat("Mood.trigger_chance",0.2+0.3*(pow(meter_manager.scale_value(),2)))
	var dmg_calc=2+round(bonus_damage*pow(meter_manager.scale_value(),1.2))
	if !countering:
		sc.set_base_stat("ContactDamager.contact_damage",dmg_calc)
		sc.set_base_stat("Ball.velocity",600 + bonus_speed*meter_manager.scale_value())
		sc.set_base_stat("HitProcessor.knockback_scale",1.0-(0.99*pow(meter_manager.scale_value(),0.7)))
		sc.set_base_stat("Ball.normalizer_speed_up",28 + bonus_norm*meter_manager.scale_value())
		#sc.set_base_stat("HitProcessor.damage_scale",1-bonus_reduction*meter_manager.scale_value())
		#meter_manager.set_meter( lerpf(meter_manager.meter,0.0,0.25*delta))
		meter_manager.lose_meter(lmr()*delta)
	else:
		#meter_manager.set_meter( lerpf(meter_manager.meter,0.0,0.125*delta))
		meter_manager.lose_meter(lmr()/2.0*delta)
	
	%DamageLabel.text = "Kinetic Dmg: "+str(dmg_calc)
func lmr():
	
	return 0.25+lose_meter_rate * pow(meter_manager.scale_value(),2)
	
var lose_meter_rate=0.75
func counter():
	if !Global.can_act(ball) or countering:
		return
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
	ball.set_velocity(dir*(ball.get_velocity().length()))
	sc.set_base_stat("Ball.velocity",200)
	
	sc.add_modifier("HitProcessor.knockback_scale",2,0.0,"DaveCounter")
	
	sc.add_modifier("HitProcessor.crit_immune",2,true,"DaveCounter")
	sc.add_modifier("Ball.velocity",1,0.25,"DaveCounter")
	sc.add_modifier("ContactDamager.enabled",2,false,"DaveCounter")
	
	sc.add_modifier("HitProcessor.damage_scale",2,0.01,"DaveCounter")
	countering=true
	#sc.add_modifier("Ball.linear_velocity",1,0.35,"VeeCountering")
	counter_arms.visible=true
	ball.add_to_group("AntiStatus")
	
	await delay(1+2.5*(1.0-meter_manager.scale_value())*pow(randf(),1.75))
	ball.remove_from_group("AntiStatus")
	uncounter()
	
func uncounter():
	if countering==true:
		sc.remove_modifier("DaveCounter")
		counter_arms.visible=false
		countering=false
		sc.add_modifier("HitProcessor.damage_scale",2,1,"DaveCounter")
		#sc.remove_modifier("VeeCountering")
