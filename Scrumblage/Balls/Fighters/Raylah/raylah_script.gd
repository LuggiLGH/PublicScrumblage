extends BehaviourScript
const RAY_FRIEND = preload("uid://d0u3kte74kmsd")
const RAY_MACE = preload("uid://fofapo0io3pu")


@onready var grapple_transform: RemoteTransform2D = $"../Rotater/GrappleTransform"
@onready var rotater: Rotater = $"../Rotater"
@onready var looper: Node = $Looper
@onready var looper_2: Node = $Looper2

var throwing=false

func _ready():
	super()
	looper.trigger.connect(spawn_ball.bind(false))
	looper_2.trigger.connect(spawn_ball.bind(true))

func spawn_ball(is_super:bool):
	var res = RAY_FRIEND
	if is_super:
		res = RAY_MACE
	
	var b = spawn_thing(res)
	var rdir = Global.get_random_direction()
	var rand_pos = Global.center + rdir *1200
	
	b.global_position = rand_pos
	await get_tree().physics_frame
	b.set_velocity(-rdir)

func grab_ball(rock):
	sc.set_base_stat("Ball.velocity",200)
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
	await get_tree().physics_frame
	
	var throw_dir = Global.dir_closest_ball(ball,rotater.vec_dir())
	
	rotater.rotation=throw_dir.angle()
	
	rock.set_velocity(throw_dir*1000)
	ball.set_velocity(-throw_dir*800)
	sc.set_base_stat("Ball.velocity",600)
	await get_tree().physics_frame
	
	rock.behaviour_script.thrown()
	throwing=false
	grapple_transform.remote_path=NodePath()
	

@onready var area_check: Area2D = $"../AreaCheck"
var thrown:BallBodyBase

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	if throwing:
		return
	var overlaps = area_check.get_overlapping_bodies()
	for i in overlaps:
		if ! i is BallBodyBase:
			return
		if i == thrown:
			continue
		
		if spawn_list.has(i):
			grab_ball(i)
			return
	
	if !overlaps.has(thrown):
		thrown=null
	
