extends "res://Balls/Fighters/Pootis/mr_pootis_script.gd"
@onready var lariat_player: AnimationPlayer = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponVisual/Lariat"

var grapple_bounces=3
func _ready() -> void:
	super()
	bonus_h_gain=2
	charge_signal.connect(lariat)
	deactivate_hitboxes()
	charge_slowdown=35
	upjump=1200
	g_dmg=10
	extra_gain = 5

var cheer_pos=0
func grapple(victim):
	if grappling!=null:
		return
	cheer_pos=0
	grapple_bounces=3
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
	sc.set_base_stat("Ball.velocity",0)
	sc.set_base_stat("Mood.disabled",true)
	sc.set_base_stat("Ball.mass",999)
	pootis_point.start()
	ball.set_velocity(ball.get_velocity().normalized())
	await get_tree().physics_frame
	ball.set_velocity(ball.get_velocity().normalized())
	default.set_visual("GrappleTaunt")
	
	$TextureRect.global_position.y = -6512.0 + ball.global_position.y - 450
	SoundQueue.play("res://Balls/Fighters/Pootis/Super/MY LOYAL FANS!.wav",1,1.4)
	
	await pootis_point.finish
	default.set_visual("Grapple")
	sc.set_base_stat("Ball.freeze_physics",false)
	
	sc.set_base_stat("Ball.velocity",200)
	sc.set_base_stat("Ball.gravity_scale",2)
	if ball.get_velocity().normalized().x>0:
		ball.set_velocity(Vector2(1,-1.425).normalized()*(upjump))
	else:
		ball.set_velocity(Vector2(-1,-1.425).normalized()*(upjump))
		
func pillar_inner():
	%Pillar1.detect_tick()
	%Pillar2.detect_tick()

func pillar_outer():
	%Pillar3.detect_tick()
	%Pillar4.detect_tick()
	
func _physics_process(delta: float) -> void:
	super(delta)
	if HitstopManager.hitstopped:
		return
	
	sc.set_base_stat("Ball.ball_scale",lerp(sc.get_stat("Ball.ball_scale"),target_scale,delta*4))
	sc.set_base_stat("Squash.active", ball.get_velocity().y>0.0 and grappling)

func boom_aoe():
	%PillarAnimation.play("Burst")
	
var last_bounced=0
func slam_check(wall):
	if wall.name=="Ground" and grappling!=null and ball.get_velocity().y<0:
		if Time.get_ticks_msec()-last_bounced<100:
			return
		last_bounced=Time.get_ticks_msec()
		if Global.game_mode==Global.GAME_MODES.ONEVONE:
			MusicManager.resume_music()
			$"../AudioStreamPlayer2D".volume_db=-80
			
		Global.quake_trigger.emit(1)
		SoundQueue.play("res://Assets/deltarune explosion.mp3",1,0.7)
		
		HitstopManager.set_histop(Global.critstop,false)
		grapple_damage(grappling)
		boom_aoe()
		
		%Cheer.play("Cheer")
		
		SoundQueue.play(cheer_list[cheer_pos%3])
		cheer_pos+=1
		Global.quake_trigger.emit(1.25)
		grapple_bounces-=1
		if grapple_bounces > 0 and grappling!=null:
			return
		
		if grappling:
			grappling.tree_exiting.disconnect(clear_grapple)
		
		#ball.set_collision_mask_value(5,true)
		#ball.set_collision_layer_value(5,true)
		free_grabbed()
		clear_grapple()
		
		ball.set_velocity(Global.get_random_direction()*200)

	
var cheer_list = ["res://Balls/Fighters/Pootis/Super/chrr1.wav","res://Balls/Fighters/Pootis/Super/chrr2.wav","res://Balls/Fighters/Pootis/Super/chrr3.wav"]
func hit_process(data):
	super(data)
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var id = data["ID"]
	if victim.is_in_group("AntiInteract"):
		return
	if attacker==ball and id=="ARMS":
		StatusEffectManager.set_effect(ball,victim,"STUNNED",0.3)
	if attacker==ball and id=="FIREPILLAR":
		StatusEffectManager.set_effect(ball,victim,"BURNING",3)
	if attacker==ball and id=="POOGRAPPLE":
		StatusEffectManager.set_effect(ball,victim,"BURNING",3)

func lariat():
	lariat_player.play("Extendretract")
	$"../Rotater".set_a_velocity(11)

func activate_hitboxes():
	sc.set_base_stat("FistHitbox.active",true)
	
func deactivate_hitboxes():
	sc.set_base_stat("FistHitbox.active",false)

var target_scale = 1.5
func charge():
	super()
	ball.add_to_group("AntiStatus")
	
	sc.set_base_stat("Ball.mass",9)
	target_scale=1.8

func uncharge():
	super()
	target_scale=1.5
	sc.set_base_stat("Ball.mass",4)
	
