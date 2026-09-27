extends BehaviourScript
const RAY_FRIEND = preload("res://Balls/Fighters/Raylah/ray_friend.tscn")
const RAY_MACE = preload("res://Balls/Fighters/Raylah/ray_mace.tscn")


@onready var grapple_transform: RemoteTransform2D = $"../Rotater/GrappleTransform"
@onready var rotater: Rotater = $"../Rotater"
@onready var looper: Node = $Looper
@onready var looper_2: Node = $Looper2

@onready var meter_manager: MeterManager = $"../MeterManager"

var throwing=false

func _ready():
	super()
	meter_manager.meter_full.connect(ability)
	
	spawn_thing(RAY_FRIEND)
	var fr2=spawn_thing(RAY_FRIEND)
	fr2.get_node("FriendlingScript").cooldown=4
func ability():
	$"../Scaler/SplashHitbox".detect_tick()
	var detect_list = $"../Scaler/SplashHitbox".get_overlapping_bodies()
	if ball.skin == "Halloween":
		$"../Scaler/GPUParticles2D".texture = load("res://Balls/Fighters/Raylah/Halloween/YellEffect/Asset Circle - Halloween.png")
		EventManager.special_move(ball,null,"res://Balls/Fighters/Raylah/Halloween/YellEffect/Raylah Yell - Halloween.mp3")
	elif ball.skin == "Filler":
		EventManager.special_move(ball,null,"res://Balls/Fighters/Raylah/Filler/giggle Raylah.mp3")
	else:
		EventManager.special_move(ball,null,"res://Balls/Fighters/Raylah/YellEffect/raylah yell.mp3")
	meter_manager.clear_meter()
	for i in spawn_list:
		if detect_list.has(i):
			i.behaviour_script.cd=i.behaviour_script.cooldown
			i.behaviour_script.unsleep()
	$"../Visuals/Default".set_visual("Yell")
	$"../Scaler/AnimationPlayer".play("Yell")
	$"../Scaler/GPUParticles2D".emitting=true
	
	var mace=spawn_thing(RAY_MACE)
	await delay(0.3)
	
	if throwing==false:
		grab_ball(mace)
	$"../Visuals/Default".set_visual("Default")
	
func grab_ball(rock):
	sc.set_base_stat("Ball.velocity",100)
	throwing=true
	grapple_transform.remote_path=rock.get_path()
	var dir = ball.global_position.direction_to(rock.global_position)
	rotater.rotation=dir.angle()
	rotater.angular_velocity=20
	rotater.prefreeze_a_velocity=20
	rock.behaviour_script.grabbed()
	thrown=rock
	
	await delay(0.4)
	if !is_instance_valid(ball):
		return
	if !is_instance_valid(rock):
		return
	await get_tree().physics_frame
	
	var throw_dir = Global.dir_closest_ball(ball,rotater.vec_dir())
	
	rotater.rotation=throw_dir.angle()
	
	rock.set_velocity(throw_dir*rock.behaviour_script.thrown_velocity)
	ball.set_velocity(-throw_dir*800)
	sc.set_base_stat("Ball.velocity",450.0)
	await get_tree().physics_frame
	
	rock.behaviour_script.thrown()
	throwing=false
	grapple_transform.remote_path=NodePath()
	

@onready var area_check: Area2D = $"../AreaCheck"
var thrown:BallBodyBase

func hit_process(data:Dictionary):
	var attacker = data["ATTACKER"]
	var victim = data["VICTIM"]
	var id = data["ID"]
	if id == "RAYYELL" and attacker == ball:
		StatusEffectManager.set_effect(ball,victim,"SPOOKED",3)

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	if throwing:
		return
	var overlaps = area_check.get_overlapping_bodies()
	for i in overlaps:
		if ! i is BallBodyBase or i.team!=ball.team:
			return
		if i == thrown:
			continue
		
		if spawn_list.has(i):
			if !i.behaviour_script.sleeping:
				
				grab_ball(i)
				return
	
	if !overlaps.has(thrown):
		thrown=null
	
