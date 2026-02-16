extends RigidBody2D
class_name BallBodyBase
signal bounce
signal bounce_wall
signal bounce_ball
signal touch_weapon
var stat_controller:StatController
@export var enabled:bool=true
@export var freeze_physics:bool=false
@export var groups:Array[String]=["Main"]
@export var velocity:float =500.0

var freezed=true
var prefreeze_l_velocity:Vector2
var prefreeze_a_velocity:float
var prefreeze_gravity:float

var team = str(randf())

@export var bounce_speed_boost :float = 300.0
@export var normalizer_rate:float = 20.0

@export var auto_cleave:bool=false
var last_movement_vector=Vector2(1,0)
@export var bounce_sfx:String="res://Sounds/chopwoodz-bounce.wav"

signal hitstop
signal starter
signal got_hit
signal team_setted
signal defeated
signal data_transfer

@onready var collision = get_node("CollisionShape2D")
var sc_r=preload("res://Balls/stat_controller.tscn")

func critted(ball):
	if ball==self:
		set_velocity(get_velocity().normalized())

func _init():
	prefreeze_l_velocity=velocity*Vector2(randf()-0.5,randf()-0.5).normalized()
	var sc=sc_r.instantiate()
	add_child(sc)
	stat_controller=sc

func _enter_tree():
	EventManager.critted.connect(critted)
	
	EventManager.round_start.connect(start_match)
	for group in groups:
		add_to_group(group)
	
	HitstopManager.set_stop.connect(hitstop_effect)
	bounce.connect(speed_bounce_boost)
	defeated.connect(queue_free)
	stat_controller.stat_changed.connect(update_stats)
	stat_controller.set_base_stat("Global.Enabled",enabled)
	stat_controller.set_base_stat("Ball.velocity",velocity)
	stat_controller.set_base_stat("Ball.bounce_speed_boost",bounce_speed_boost)
	stat_controller.set_base_stat("Ball.normalizer_rate",normalizer_rate)
	stat_controller.set_base_stat("Ball.gravity_scale",gravity_scale)
	
func _ready():
	stat_controller.set_base_stat("Ball.collision_disabled",collision.disabled)
	stat_controller.set_base_stat("Ball.collision_scale",collision.scale)
	
func update_stats(stat_name,new_val):
	match stat_name:
		"Global.Enabled":
			if freeze_physics==false:
				set_deferred("freeze",!new_val)
			else:
				set_deferred("freeze",true)
			if new_val:
				set_deferred("process_mode",Node.PROCESS_MODE_INHERIT)
			else:
				set_deferred("process_mode",Node.PROCESS_MODE_DISABLED)
		"Ball.velocity":
			velocity=new_val
		"Ball.bounce_speed_boost":
			bounce_speed_boost=new_val
		"Ball.normalizer_rate":
			normalizer_rate=new_val
		"Ball.collision_disabled":
			collision.set_deferred("disabled",new_val)
		"Ball.collision_scale":
			collision.set_deferred("scale",new_val)
		"Ball.gravity_scale":
			gravity_scale=new_val
		"Ball.linear_velocity":
			if name=="PhilMirrorBall":
				print("PMB")
				print(prefreeze_l_velocity)
				print(linear_velocity)
				print(new_val)
			
			if freezed:
				#last_movement_vector=new_val
				prefreeze_l_velocity=new_val
			else:
				linear_velocity=new_val
				prefreeze_l_velocity=linear_velocity
			

func set_team(tname):
	team=tname
	team_setted.emit(tname)
	
func speed_bounce_boost():
	
	if name=="PhilMirrorBall":
		print("Bounce")
	set_velocity(get_velocity().normalized() * (velocity+bounce_speed_boost))


func get_velocity():
	if freezed:
		return prefreeze_l_velocity
	else:
		return linear_velocity

func set_velocity(val):
	stat_controller.set_base_stat("Ball.linear_velocity",val)

func add_velocity(val):
	stat_controller.set_base_stat("Ball.linear_velocity",get_velocity()+val)

func _physics_process(delta):
	if linear_velocity==Vector2.ZERO:
		return
	prefreeze_l_velocity=linear_velocity
	
	var target_vel = linear_velocity.normalized() * velocity
	var diff = target_vel - linear_velocity
	var strength = (diff.length()/15.0) * normalizer_rate
	
	linear_velocity = linear_velocity.move_toward(
		target_vel,
		strength * delta
	)

func hitstop_effect(truefalse):
	if truefalse and freezed==false:
		hitstop.emit(true)
		freezed=true
		if name=="PhilMirrorBall":
			print("Hitstop")
		set_velocity(prefreeze_l_velocity)
		linear_velocity = Vector2.ZERO
		prefreeze_a_velocity=angular_velocity
		angular_velocity=0.0
		#gravity_scale = 0.0
	elif !truefalse and freezed==true:
		hitstop.emit(false)
		freezed=false
		if name=="PhilMirrorBall":
			print("Hitstop2")
		set_velocity(prefreeze_l_velocity)
		angular_velocity=prefreeze_a_velocity
		#gravity_scale = prefreeze_gravity
		



func start_match():
	hitstop_effect(false)
	starter.emit()
	set_velocity((Vector2(randf()-0.5,randf()-0.5).normalized()*velocity))


func _on_body_entered(body):
	bounce.emit()
	if bounce_sfx!="":
		SoundQueue.play(bounce_sfx,1.0,0.2)
	if body is StaticBody2D:
		bounce_wall.emit(body)
		
	if body is BallBodyBase:
			
		bounce_ball.emit(body)
