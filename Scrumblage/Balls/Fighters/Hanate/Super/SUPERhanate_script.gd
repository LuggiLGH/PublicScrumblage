extends "res://Balls/Fighters/Hanate/hanate_script.gd"

func _ready():
	super()
	maxed = true
	
func charge():
	health_manager.add_overhealth(max_stacks)
	super()

func random_spell() -> void:
	random_atk = randi_range(0,3)
	#random_atk = 0
	#if random_atk == last_atk:
		#random_spell()
		#return
	if random_atk == 0:
		charge()
	elif random_atk == 1:
		lazer()
	elif random_atk == 2:
		starstorm()
	elif random_atk == 3:
		cutter()
	#last_atk = random_atk

func cutter() -> void:
	if active:
		return
	active = true
	
	sc.set_base_stat("Ball.velocity",200)
	sc.set_base_stat("Ball.normalizer_speed_down",120)
	sc.set_base_stat("Ball.bounce_speed_boost",0)
	
	autogain.enabled=true
	autogain.gain_rate/=2
	meter_manager.set_meter(0)
	
	$"../Visuals/Default".set_visual("Casting")
	SoundQueue.play("uid://ud5tbqj4o0h0",1.4, 0.7)
	
	await delay(0.4)
	
	sc.set_base_stat("HitProcessor.knockback_scale",0.01)
	%HanateShine.emitting = true
	SoundQueue.play("uid://du7q4whl7sh2k",1,0.8)
	
	await delay(0.1)
	
	if !Global.can_act(ball):
		cutter_end()
		return
	
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".active = false
	SoundQueue.play("uid://be7kgr5gnpj61",0.7,0.75)
	shoot_cutters()
	
	if maxed:
		await delay(0.7)
		SoundQueue.play("uid://be7kgr5gnpj61",0.7,0.75)
		shoot_cutters()

	await delay(0.65)
	cutter_end()
	
var cutters_res = load("res://Balls/Fighters/Hanate/Super/CometCutter.tscn")

# TEMP FUNCTIONALITY
func shoot_cutters():
	for i in range(4):
		var newb = spawn_thing(cutters_res)
		var dir = Global.dir_closest_ball(ball,rotater.vec_dir())
	
		newb.global_position = ball.global_position
		newb.behaviour_script.hit_gain.meter_manager = meter_manager
	
		if i == 0:
			newb.behaviour_script.rotater.rotate_to(0.75, 0.0)
		if i == 1:
			newb.behaviour_script.rotater.rotate_to(-0.75, 0.0)
			newb.behaviour_script.reverse()
		if i == 2:
			newb.behaviour_script.rotater.rotate_to(2, 0.0)
		if i == 3:
			newb.behaviour_script.rotater.rotate_to(-2, 0.0)
			newb.behaviour_script.reverse()
			
		newb.set_velocity(Vector2.ZERO)
	
func cutter_end() -> void:
	$"../Visuals/Default".set_visual("Default")
	active = false
	autogain.gain_rate*=2
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".active = true
	sc.set_base_stat("Ball.velocity",650)
	sc.set_base_stat("Ball.bounce_speed_boost",420)
	sc.set_base_stat("Ball.normalizer_speed_down",20)
	sc.set_base_stat("Ball.normalizer_speed_up",150)
	sc.set_base_stat("HitProcessor.knockback_scale",1.0)
	await delay(0.5)
	
	sc.set_base_stat("Ball.normalizer_speed_up",20)
func lazer_sound():
	SoundQueue.play("uid://cku5keh4epjx2", 1, 0.8)
	lazer_start.play()
	await lazer_start.finished
	if lazering:
		lazer_loop.play()

func lazer_end():
	super()
	lazer_start.stop()
	
func scale(meter_scale: float) -> void:
	meter_gain(meter_scale)
	
	SoundQueue.play("uid://djkl8sbadet4j",randf_range(1.14, 1.22),0.2)
	%EnergyGather.emitting = true
	%GatherShine.emitting = true
	
	partial_scale_hits = 0
	# Gain meter when hitting an opponent
	
	if initial_team != ball.team:
		return
