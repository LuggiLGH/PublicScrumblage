extends BehaviourScript

@onready var looper: Node = $Looper
@onready var after_imager: Node = $AfterImager

var charging:bool=false

func _ready() -> void:
	
	super()
	looper.trigger.connect(charge)
	ball.bounce_wall.connect(slam_check)
	EventManager.critter.connect(crit_check)

func crit_check(vall):
	if vall==ball and charging:
		can_crit=false

var charge_time:float=0.0
var can_crit:bool=true

var extra_gain = 1.5
var bonus_h_gain = 1.2
func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	if !charging:
		print(%Looper.progress_scale())
		sc.set_base_stat("HitProcessor.damage_scale",lerpf(1.0,charge_resist,pow(%Looper.progress_scale(),1.5)))
	%MeterAutogain.gain_rate = 1.5 + extra_gain*(1.0-%HealthManager.health_scale())
	%GainHurt.multiplier = 1.2 + bonus_h_gain * (1.0-%HealthManager.health_scale())
	if charging:
		sc.set_base_stat("Ball.bounce_speed_boost",ball.get_velocity().length())
		if !super_charging:
			sc.set_base_stat("ContactDamager.contact_damage",1+int(charge_dmg*pow(ball.get_velocity().length()/charge_velo,0.8)))
			sc.set_base_stat("ContactDamager.knockback",max(1,charge_knockback*pow(ball.get_velocity().length()/charge_velo,0.8)))
			if can_crit:
				sc.set_base_stat("ContactDamager.crit_chance",lerpf(0.1,crit_rate,pow(ball.get_velocity().length()/charge_velo,2)))
			else:
				sc.set_base_stat("ContactDamager.crit_chance",0)
		else:
			sc.set_base_stat("ContactDamager.contact_damage",0.0)
			sc.set_base_stat("ContactDamager.knockback",1)
			sc.set_base_stat("ContactDamager.crit_chance",0)
		charge_time+=delta
		if ball.get_velocity().length()<80 and charge_time>0.15 or charge_time > 2:
			uncharge()
	else:
		if boom_value < 1:
			boom_value += delta
			collision_shape_2d.shape.radius = boom_value*1000
			sc.set_base_stat("BOOM.damage",boom_dmg*clampf(1.0-boom_value,0,1))
			sc.set_base_stat("BOOM.knockback",700*clampf(1.0-boom_value,0,1))
			if boom_value>=1:
				sc.set_base_stat("ExplodeHitbox.active",false)
		else:
			super_boom.active=false
var boom_dmg = 8
var charge_dmg = 10
var charge_velo = 1800
var charge_knockback = 600
var crit_rate = 0.3

var charge_resist=0.5
func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var id = data["ID"]
	if attacker==ball:
		if super_charging and grappling==null:
			if victim is BallBodyBase:
				if victim.team!=attacker.team and !victim.is_in_group("AntiGrapple") and !victim.is_in_group("AntiInteract"):
					grapple(victim)
					if victim.is_in_group("Main"):
						meter_manager.clear_meter()
					return
		
var super_charging=false
var grappling

func clear_grapple():
	super_boom.active=false
	super_boom.ignore_list.clear()
	looper.active=true
	ball.remove_from_group("AntiGrapple")
	ball.remove_from_group("AntiStatus")
	if Global.game_mode==Global.GAME_MODES.ONEVONE:
		$"../Camera2D".enabled=false
	default.set_visual("Default")
	super_charging=false
	uncharge()
	after_imager.active=false
	sc.set_base_stat("Ball.gravity_scale",0.0)
	grappling=null
	sc.set_base_stat("Mood.disabled",false)
	await get_tree().physics_frame
	
	await delay(0.12)
	sc.set_base_stat("HitProcessor.immune",false)

@onready var grapple_transform: RemoteTransform2D =$"../GrappleTransform"

@onready var pootis_point: Node2D = $"../PootisPoint"
@onready var default: Node2D = $"../Visuals/Default"
signal grapple_signal

func grapple(victim):
	if grappling!=null:
		return
	super_boom.ignore_list.append(victim)
	grapple_signal.emit()
	looper.active=false
	looper.timer=0.0
	SoundQueue.play("res://Sounds/hurt_sfx.wav")
	ball.add_to_group("AntiGrapple")
	ball.add_to_group("AntiStatus")
	uncharge()
	
	after_imager.active=true
	grappling=victim
	grappling.tree_exiting.connect(clear_grapple)
	var b_state_controller:StatController=victim.stat_controller
	b_state_controller.add_modifier("Global.Enabled",0,false,"POOGrapple")
	grapple_transform.remote_path=victim.get_path()
	var dir = ball.global_position.direction_to(victim.global_position)
	
	sc.set_base_stat("Ball.freeze_physics",true)
	sc.set_base_stat("HitProcessor.immune",true)
	sc.set_base_stat("ContactDamager.enabled",false)
	sc.set_base_stat("Mood.disabled",true)
	sc.set_base_stat("Ball.mass",999)
	EventManager.special_move(ball,null,"res://Balls/Fighters/Pootis/muscle power.mp3")
	pootis_point.start()
	ball.set_velocity(ball.get_velocity().normalized())
	default.set_visual("GrappleTaunt")
	
	$TextureRect.global_position.y = -6512.0 + ball.global_position.y - 450
	
	
	await pootis_point.finish
	ball.set_collision_mask_value(5,false)
	ball.set_collision_layer_value(5,false)
	SoundQueue.play("res://Balls/Fighters/Pootis/heavenly.mp3")
	default.set_visual("Grapple")
	sc.set_base_stat("Ball.freeze_physics",false)
	
	sc.set_base_stat("Ball.gravity_scale",2)
	ball.set_velocity(Vector2.UP*(upjump))
	
	if Global.game_mode==Global.GAME_MODES.ONEVONE:
		MusicManager.pause_music()
		SoundQueue.play("res://Balls/Fighters/Pootis/no following.wav")
		$"../Camera2D".enabled=true
		$"../Camera2D".make_current()
		
	
	await delay(0.25)
	while ball.get_velocity().y<0:
		await delay(0)
	if grappling!=null:
		
		await delay(0)
		
		SoundQueue.play("res://Balls/Fighters/Pootis/pootis.mp3")
	
	await delay(0.25)
	while ball.get_velocity().y<0:
		await delay(0)
	if grappling!=null:
		
		await delay(1.5)
		
		SoundQueue.play("res://Balls/Fighters/Pootis/buster.wav")
	

var upjump=4100

func slam_check(wall):
	if wall.name=="Ground" and grappling!=null and ball.get_velocity().y<0:
		
		if Global.game_mode==Global.GAME_MODES.ONEVONE:
			MusicManager.resume_music()
			$"../AudioStreamPlayer2D".volume_db=-80
			
		Global.quake_trigger.emit(1)
		grappling.tree_exiting.disconnect(clear_grapple)
		$"../Boom2".global_position=ball.global_position
		$"../Boom2/AnimationPlayer".play("Boom")
		SoundQueue.play("res://Assets/deltarune explosion.mp3",1,0.7)
		
		ball.set_collision_mask_value(5,true)
		ball.set_collision_layer_value(5,true)
		looper.active=true
		#var bodies = danger_zone.get_overlapping_bodies()
		#bodies.erase(ball)
		#bodies.erase(grappling)
		grapple_damage(grappling)
		boom_aoe()
		free_grabbed()
		Global.quake_trigger.emit(1.25)
		#for i in bodies:
			#if !i is BallBodyBase:
				#continue
			#if i.team==ball.team:
				#continue
			#grapple_damage(i)
		
		clear_grapple()
		ball.set_velocity(Global.get_random_direction()*200)
		StatusEffectManager.set_effect(ball,ball,"INSTAHEAL",10)

var g_dmg=40
func grapple_damage(victim):
	var dir = ball.global_position.direction_to(victim.global_position)
	var data_dict={"DAMAGE":g_dmg,
				"ATTACKER":ball,
				"VICTIM":victim,
				"KNOCKBACK":380,
				"DIRECTION":dir,
				"SELF_KNOCKBACK":0,
				"CRIT_CHANCE":1.0,
				"CRIT_MULTIPLIER":1,
				"TYPE":["EXPLOSION"],
				"SFX":"",
				"ID":"POOGRAPPLE"}
	EventManager.hit.emit(data_dict)

@onready var super_boom: Hitbox = $"../SuperBoom"
@onready var collision_shape_2d: CollisionShape2D = $"../SuperBoom/CollisionShape2D"
@onready var boom_damager: HitboxDamager = $"../SuperBoom/HitboxDamager"
var boom_value = 1.0

func boom_aoe():
	boom_value=0
	await HitstopManager.resume
	super_boom.global_position=ball.global_position
	
	super_boom.ignore_tick.clear()
	super_boom.active=true
	$"../SuperBoom/CPUParticles2D".emitting=true


func free_grabbed():
	if grappling!=null:
		default.set_visual("Default")
		if Global.game_mode==Global.GAME_MODES.ONEVONE:
			$"../Camera2D".enabled=false
		
		
		sc.set_base_stat("Ball.mass",4)
		sc.set_base_stat("Hitbox.collision_disabled",true)
		grapple_transform.remote_path=NodePath()
		ball.remove_from_group("AntiGrapple")
	
		grappling.stat_controller.remove_modifier("POOGrapple")

@onready var meter_manager: MeterManager = $"../MeterManager"
@onready var meter_autogain: Node = $MeterAutogain

signal charge_signal

func charge():
	if charging or grappling:
		return
	charge_time=0.0
	if meter_manager.is_full():
		meter_manager.set_meter(65)
		super_charging=true
		can_crit=true
		$AfterImager.delay = 0.01
		$AfterImager.duration = 0.5
		$AfterImager.starting_a = 0.9
		
		sc.set_base_stat("HitProcessor.immune",true)
	else:
		sc.set_base_stat("HitProcessor.damage_scale",charge_resist)
		charge_signal.emit()
		$AfterImager.delay = 0.03
		$AfterImager.duration = 0.25
		$AfterImager.starting_a = 0.6
		super_charging=false
		
		
	charging=true
	default.set_visual("Charge")
	sc.set_base_stat("Ball.mass",9)
	sc.set_base_stat("Ball.normalizer_speed_down",40)
	sc.set_base_stat("ContactDamager.enabled",true)
	sc.set_base_stat("Ball.velocity",0)
	after_imager.active=true
	var dir = Global.dir_closest_ball(ball)
	dir = ball.get_velocity().normalized()
	sc.set_base_stat("HitProcessor.knockback_scale",0.0)
	await get_tree().physics_frame
	ball.set_velocity(dir*charge_velo)
	
	#sc.set_base_stat("HitProcessor.damage_scale",0.5)
var charge_slowdown=40
func uncharge():
	
	charging=false
	default.set_visual("Default")
	sc.set_base_stat("Ball.mass",4)
	sc.set_base_stat("ContactDamager.enabled",false)
	sc.set_base_stat("Ball.normalizer_speed_down",30)
	sc.set_base_stat("HitProcessor.knockback_scale",1.0)
	sc.set_base_stat("Ball.velocity",200)
	#sc.set_base_stat("HitProcessor.damage_scale",1)
	sc.set_base_stat("HitProcessor.damage_scale",1)
	
	sc.set_base_stat("Ball.bounce_speed_boost",150)
	after_imager.active=false
	sc.set_base_stat("HitProcessor.immune",false)
