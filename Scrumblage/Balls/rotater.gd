extends Node2D
class_name Rotater
@export var ball:BallBodyBase
@export var hitbox_damager:HitboxDamager
@export var clash_bouncer:ClashBouncer
@export var rotation_rate:float = 3.5
var angular_velocity:float
var prefreeze_a_velocity:float

@export var normalizer_rate:float = 11.0
@export var bounce_spin_boost :float = 6
@export var cleave :bool = false

signal angulize

func _enter_tree():
	hitbox_damager.hit.connect(cleave_check)
	clash_bouncer.clash.connect(flipper)
	ball.bounce.connect(spin_bounce_boost)
	ball.hitstop.connect(hitstop_effect)
	ball.starter.connect(start)
	
func cleave_check():
	if cleave:
		return
	flipper()
	
func flipper():
	angular_velocity *=-1.0
	angulize.emit(sign(angular_velocity))
	
func start():
	angular_velocity=rotation_rate
	
func _physics_process(delta):
	rotation_degrees+=angular_velocity
	angular_velocity = move_toward(angular_velocity, sign(angular_velocity)*rotation_rate, normalizer_rate*delta)
	
func spin_bounce_boost():
	var dir = sign(angular_velocity)
	angular_velocity = dir * (rotation_rate+bounce_spin_boost)
	
func hitstop_effect(truefalse):
	if truefalse:
		prefreeze_a_velocity=angular_velocity
		angular_velocity = 0.0
	elif !truefalse:
		angular_velocity = prefreeze_a_velocity
