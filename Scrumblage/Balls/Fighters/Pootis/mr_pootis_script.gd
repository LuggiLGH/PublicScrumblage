extends BehaviourScript

@onready var looper: Node = $Looper
@onready var after_imager: Node = $AfterImager

var charging:bool=false

func _ready() -> void:
	
	super()
	looper.trigger.connect(charge)
	ball.bounce_wall.connect(slam_check)
	
	if ball.skin == "Summer":
		$"../Visuals/Default/Default".texture = load("res://Balls/Fighters/Pootis/PootisMainSummer.png")
		$"../Visuals/Hurt/Hurt".texture = load("res://Balls/Fighters/Pootis/PootisHurtSummer.png")
		$"../Visuals/Charge".texture = load("res://Balls/Fighters/Pootis/PootisActiveSummer.png")
		$"../Visuals/Grapple/Glasses".visible=true
		$"../Visuals/GrappleTaunt".texture = load("res://Balls/Fighters/Pootis/PootisActiveSummer.png")
		$"../StatsUI/BallStatDisplay/BattleBar/Icon".texture = load("res://Balls/Fighters/Pootis/PootisActiveSummer.png")
		$"../StatsUI/BallStatDisplay/VsSplash/SPLASHART/Summer".visible=true

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	if charging:
		sc.set_base_stat("Ball.bounce_speed_boost",ball.get_velocity().length())
		if !super_charging:
			sc.set_base_stat("ContactDamager.contact_damage",charge_dmg*pow(ball.get_velocity().length()/charge_velo,1))
			sc.set_base_stat("ContactDamager.knockback",max(1,charge_knockback*pow(ball.get_velocity().length()/charge_velo,1.5)))
			sc.set_base_stat("ContactDamager.crit_chance",crit_rate*pow(ball.get_velocity().length()/charge_velo,6.5))
		else:
			sc.set_base_stat("ContactDamager.contact_damage",0.0)
			sc.set_base_stat("ContactDamager.knockback",1)
			sc.set_base_stat("ContactDamager.crit_chance",0)
		
		if ball.get_velocity().length()<50:
			uncharge()
	else:
		if boom_value < 1:
			boom_value += delta
			collision_shape_2d.shape.radius = boom_value*1000
			sc.set_base_stat("BOOM.damage",8*(1.0-boom_value))
			sc.set_base_stat("BOOM.knockback",700*(1.0-boom_value))
			if boom_value>=1:
				sc.set_base_stat("ExplodeHitbox.active",false)
			
			
var charge_dmg = 10
var charge_velo = 1600
var charge_knockback = 600
var crit_rate = 1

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
	
	$"../Camera2D".enabled=false
	$"../Visuals/Grapple".visible=false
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

func grapple(victim):
	if grappling!=null:
		return
	
	looper.active=false
	looper.timer=0.0
	SoundQueue.play("res://Sounds/hurt_sfx.wav")
	ball.add_to_group("AntiGrapple")
	uncharge()
	
	after_imager.active=true
	grappling=victim
	grappling.tree_exiting.connect(clear_grapple)
	var b_state_controller:StatController=victim.stat_controller
	b_state_controller.add_modifier("Global.Enabled",0,false,"POOGrapple")
	#b_state_controller.add_modifier("HitProcessor.immune",2,false,"VeeGrapple")
	grapple_transform.remote_path=victim.get_path()
	var dir = ball.global_position.direction_to(victim.global_position)
	
	sc.set_base_stat("Ball.freeze_physics",true)
	sc.set_base_stat("HitProcessor.immune",true)
	sc.set_base_stat("ContactDamager.enabled",false)
	sc.set_base_stat("Mood.disabled",true)
	#ball.set_collision_mask_value(5,false)
	sc.set_base_stat("Ball.mass",99)
	EventManager.special_move(ball,null,"res://Balls/Fighters/Pootis/POOTIS_BUSTER.mp3")
	pootis_point.start()
	ball.set_velocity(ball.get_velocity().normalized())
	$"../Visuals/GrappleTaunt".visible=true
	await pootis_point.finish
	SoundQueue.play("res://Balls/Fighters/Pootis/deep_jump.wav",0.7,0.65)
	$"../Visuals/Grapple".visible=true
	sc.set_base_stat("Ball.freeze_physics",false)
	MusicManager.pause_music()
	$"../AudioStreamPlayer2D".play()
	$"../AudioStreamPlayer2D".volume_db=0
	sc.set_base_stat("Ball.gravity_scale",2)
	$"../Visuals/GrappleTaunt".visible=false
	ball.set_velocity(Vector2.UP*(3100))
	
	$"../Camera2D".enabled=true
	$"../Camera2D".make_current()
	await delay(0.25)
	while ball.get_velocity().y<0:
		await delay(0.1)
	if grappling!=null:
		await delay(0.5)
		SoundQueue.play("res://Balls/Fighters/Pootis/Heavy_battlecry05.wav")
		

func slam_check(wall):
	if wall.name=="Ground" and grappling!=null:
		MusicManager.resume_music()
		$"../AudioStreamPlayer2D".volume_db=-80
		Global.quake_trigger.emit(1)
		grappling.tree_exiting.disconnect(clear_grapple)
		$"../Boom2".global_position=ball.global_position
		$"../Boom2/AnimationPlayer".play("Boom")
		SoundQueue.play("res://Assets/deltarune explosion.mp3",1,0.7)
		
		looper.active=true
		#var bodies = danger_zone.get_overlapping_bodies()
		#bodies.erase(ball)
		#bodies.erase(grappling)
		super_boom.ignore_tick[grappling]=3.0
		grapple_damage(grappling)
		boom_aoe()
		free_grabbed()
		#
		#for i in bodies:
			#if !i is BallBodyBase:
				#continue
			#if i.team==ball.team:
				#continue
			#grapple_damage(i)
		
		clear_grapple()
		ball.set_velocity(Global.get_random_direction()*200)


func grapple_damage(victim):
	var dir = ball.global_position.direction_to(victim.global_position)
	var data_dict={"DAMAGE":40,
				"ATTACKER":ball,
				"VICTIM":victim,
				"KNOCKBACK":380,
				"DIRECTION":dir,
				"SELF_KNOCKBACK":ball.get_velocity().length(),
				"CRIT_CHANCE":1.0,
				"CRIT_MULTIPLIER":1,
				"TYPE":["EXPLOSION"],
				"SFX":"",
				"ID":"VEEGRAPPLE"}
	EventManager.hit.emit(data_dict)

@onready var super_boom: Hitbox = $"../SuperBoom"
@onready var collision_shape_2d: CollisionShape2D = $"../SuperBoom/CollisionShape2D"
@onready var boom_damager: HitboxDamager = $"../SuperBoom/HitboxDamager"
var boom_value = 1.0

func boom_aoe():
	await HitstopManager.resume
	super_boom.global_position=ball.global_position
	sc.set_base_stat("ExplodeHitbox.active",true)
	boom_value=0
	$"../SuperBoom/CPUParticles2D".emitting=true


func free_grabbed():
	if grappling!=null:
		$"../Visuals/Grapple".visible=false
		$"../Camera2D".enabled=false
		
		
		#ball.set_collision_mask_value(5,true)
		sc.set_base_stat("Ball.mass",4)
		sc.set_base_stat("Hitbox.collision_disabled",true)
		grapple_transform.remote_path=NodePath()
		ball.remove_from_group("AntiGrapple")
	
		grappling.stat_controller.remove_modifier("POOGrapple")

@onready var meter_manager: MeterManager = $"../MeterManager"



func charge():
	if charging or grappling:
		return
	if meter_manager.is_full():
		meter_manager.set_meter(75)
		super_charging=true
		$AfterImager.delay = 0.01
		$AfterImager.duration = 0.4
		$AfterImager.starting_a = 0.9
		
		sc.set_base_stat("HitProcessor.immune",true)
		#$"../Visuals/Grapple".visible=true
	else:
		$AfterImager.delay = 0.03
		$AfterImager.duration = 0.3
		$AfterImager.starting_a = 0.6
		super_charging=false
		
		
	
	
	charging=true
	$"../Visuals/Charge".visible=true
	sc.set_base_stat("Ball.mass",9)
	sc.set_base_stat("Ball.normalizer_speed_up",30)
	sc.set_base_stat("ContactDamager.enabled",true)
	sc.set_base_stat("Ball.velocity",0)
	after_imager.active=true
	var dir = Global.dir_closest_ball(ball)
	dir = ball.get_velocity().normalized()
	ball.set_velocity(dir*1600)
	sc.set_base_stat("HitProcessor.knockback_scale",0.0)
	
	#sc.set_base_stat("HitProcessor.damage_scale",0.5)
	
func uncharge():
	charging=false
	$"../Visuals/Charge".visible=false
	
	$"../Visuals/Grapple".visible=false
	sc.set_base_stat("Ball.mass",4)
	sc.set_base_stat("ContactDamager.enabled",false)
	sc.set_base_stat("Ball.normalizer_speed_down",30)
	sc.set_base_stat("HitProcessor.knockback_scale",1.0)
	sc.set_base_stat("Ball.velocity",200)
	#sc.set_base_stat("HitProcessor.damage_scale",1)
	
	sc.set_base_stat("Ball.bounce_speed_boost",150)
	after_imager.active=false
	sc.set_base_stat("HitProcessor.immune",false)
