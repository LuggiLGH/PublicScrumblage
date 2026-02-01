extends RigidBody2D
class_name BallBodyBase
signal bounce
signal bounce_wall
signal bounce_ball

@export var group:String="Balls"
@export var velocity:float =500.0

var freezed=true
var prefreeze_l_velocity:Vector2
var prefreeze_gravity:float

var team = str(randf())

@export var bounce_speed_boost :float = 300.0
@export var normalizer_rate:float = 20.0

var last_movement_vector=Vector2(1,0)

signal hitstop
signal starter
signal got_hit
signal set_team
signal defeated

func _enter_tree():
	EventManager.round_start.connect(start_match)
	add_to_group(group)
	
	HitstopManager.set_stop.connect(hitstop_effect)
	bounce.connect(speed_bounce_boost)
	defeated.connect(queue_free)


func add_team(tname):
	team=tname
	set_team.emit(tname)
	
func speed_bounce_boost():
	set_velocity(get_velocity().normalized() * (velocity+bounce_speed_boost))


func get_velocity():
	if freezed:
		return prefreeze_l_velocity
	else:
		return linear_velocity

func set_velocity(val):
	if freezed:
		last_movement_vector=val
		prefreeze_l_velocity=val
	else:
		linear_velocity=val

func _physics_process(delta):
	if linear_velocity==Vector2.ZERO:
		return
	last_movement_vector=linear_velocity
	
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
		prefreeze_l_velocity=linear_velocity
		linear_velocity = Vector2.ZERO
		#gravity_scale = 0.0
	elif !truefalse and freezed==true:
		hitstop.emit(false)
		freezed=false
		linear_velocity = prefreeze_l_velocity
		#gravity_scale = prefreeze_gravity
		




func start_match():
	hitstop_effect(false)
	starter.emit()
	set_velocity((Vector2(randf()-0.5,randf()-0.5).normalized()*velocity))


func _on_body_entered(body):
	bounce.emit()
	SoundQueue.play("res://Sounds/chopwoodz-bounce.wav",1.0,0.15)
	if body is StaticBody2D:
		bounce_wall.emit()
		
	if body is BallBodyBase:
			
		bounce_ball.emit(body)
