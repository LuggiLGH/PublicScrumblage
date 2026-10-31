extends BehaviourScript


var emotion_stage=1:
	set(val):
		if val>emotion_stage:
			SoundQueue.play("res://Sounds/acceleration-sfx_G_minor.wav")
		elif val<emotion_stage:
			SoundQueue.play("res://Sounds/dark-techno-fx-dark-shot.wav")
			
		emotion_stage=val
		match emotion_stage:
			1:
				$"../Aggressive".disabled=true
				sc.set_base_stat("Hitbox.active",false)
				$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".modulate=Color(0.0, 0.0, 0.0, 0.333)
				%CD.texture_progress=load("res://Balls/Fighters/Kien/Hiro_Clack_Summer2.png")
				%CD.texture_under=load("res://Balls/Fighters/Kien/Hiro_Clack_Summer2.png")
			2: 
				sc.set_base_stat("Hitbox.active",true)
				$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".modulate=Color(1.0, 1.0, 1.0, 1.0)
				%CD.texture_progress=load("res://Balls/Fighters/Kien/Hiro_Clack2.png")
				%CD.texture_under=load("res://Balls/Fighters/Kien/Hiro_Clack2.png")
			3: 
				$"../Aggressive".disabled=true
				%CD.texture_progress=load("res://Balls/Fighters/Kien/Hiro_Clack1.png")
				%CD.texture_under=load("res://Balls/Fighters/Kien/Hiro_Clack1.png")
			4: 
				$"../Aggressive".disabled=false
				%CD.texture_progress=load("res://Balls/Fighters/Kien/Hiro_Clack_Summer1.png")
				%CD.texture_under=load("res://Balls/Fighters/Kien/Hiro_Clack_Summer1.png")
			5: 
				%CD.texture_progress=load("res://Balls/Fighters/Kien/Hiro_Clack_SummerVSArt.png")
				%CD.texture_under=load("res://Balls/Fighters/Kien/Hiro_Clack_SummerVSArt.png")
				
func _ready():
	super()
	emotion_stage=1
	%Looper.trigger.connect(emoswitch)

func hit_process(data:Dictionary):
	
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker ==ball:
		if data["CRIT"]:
			StatusEffectManager.set_effect(ball,victim,"STUNNED",1.5)
			StatusEffectManager.set_effect(ball,victim,"BURNING",4)

func eff_rng():
	return lerpf(0.75,0.25,%MeterManager.scale_value())

func emoswitch():
	var rng = randf()
	match emotion_stage:
		
		1:
			emotion_stage = 2 if rng>eff_rng() else 1
		2:
			emotion_stage = 3 if rng>eff_rng() else 1
		3:
			emotion_stage = 4 if rng>eff_rng() else 2
		4:
			emotion_stage = 5 if rng>eff_rng() else 3
		5:
			emotion_stage = 5 if rng>eff_rng() else 4
	
func _process(delta: float) -> void:
	
	%CD.value = %Looper.timer/%Looper.delay_time * 100.0
	
func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	var crit=lerpf(0.02,0.6,pow(emotion_stage/5.0,3.5))
	%CritChance.text = "Chance:"+str(1.0-eff_rng())
	%Looper.delay_time = lerpf(4.0,4.0,%HealthManager.health_scale())
	sc.set_base_stat("Rotater.rotation_rate",lerpf(sc.get_stat("Rotater.rotation_rate"),lerpf(0,10,pow(emotion_stage/5.0,1.35)),delta))
	sc.set_base_stat("Rotater.bounce_spin_boost",lerpf(0,7,pow(emotion_stage/5.0,1.35)))
	sc.set_base_stat("HitboxDamager.crit_chance",crit+1)
	sc.set_base_stat("Ball.velocity",lerpf(150,820,pow(emotion_stage/5.0,1.3)))
	sc.set_base_stat("Ball.bounce_speed_boost",lerpf(9,450,pow(emotion_stage/5.0,1.5)))
	
