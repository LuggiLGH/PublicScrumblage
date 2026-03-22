extends Node2D
class_name Rotater

@export var ball: BallBodyBase
var stat_controller: StatController

@export var hitbox: Hitbox
@export var clash_bouncer: ClashBouncer

@export var locked: bool = false
@export var rotation_rate: float = 3.5
var angular_velocity: float
var prefreeze_a_velocity: float

@export var normalizer_rate: float = 11.0
@export var bounce_spin_boost: float = 6
@export var flipper_min: float = 1.0
@export var cleave: bool = false
#@export var mood_trigger: Mood
@export var aiming: bool = false
@export var aim_speed: float = 0.1

@export var stat_name:String="Rotater"

@export var spin_dir: float = 0.0

signal angulize

func critted(cball):
	return
	if cball == ball:
		set_a_velocity(spin_dir * rotation_rate)


func connect_signals():
	EventManager.critted.connect(critted)
#
	#if mood_trigger:
		#mood_trigger.trigger_behaviour.connect(spin_bounce_boost)

	if hitbox:
		hitbox.hit_ball.connect(cleave_check)

	if clash_bouncer:
		clash_bouncer.clash.connect(flipper)

	ball.bounce.connect(spin_bounce_boost)
	ball.hitstop.connect(hitstop_effect)

	stat_controller = ball.stat_controller
	stat_controller.stat_changed.connect(update_stats)

	stat_controller.set_base_stat(stat_name+".locked", locked)
	stat_controller.set_base_stat(stat_name+".rotation_rate", rotation_rate)
	stat_controller.set_base_stat(stat_name+".normalizer_rate", normalizer_rate)
	stat_controller.set_base_stat(stat_name+".bounce_spin_boost", bounce_spin_boost)
	stat_controller.set_base_stat(stat_name+".cleave", cleave)
	stat_controller.set_base_stat(stat_name+".visible", visible)
	stat_controller.set_base_stat(stat_name+".scale", scale)
	stat_controller.set_base_stat(stat_name+".flipper_min", flipper_min)

func update_stats(stat, new_val):
	if stat == stat_name + ".angular_velocity":
		if ball.freezed:
			prefreeze_a_velocity = new_val
		else:
			angular_velocity = new_val
			if new_val != 0:
				spin_dir = sign(new_val)

	elif stat == stat_name + ".rotation_rate":
		rotation_rate = new_val

	elif stat == stat_name + ".locked":
		locked = new_val

	elif stat == stat_name + ".normalizer_rate":
		normalizer_rate = new_val

	elif stat == stat_name + ".bounce_spin_boost":
		bounce_spin_boost = new_val

	elif stat == stat_name + ".cleave":
		cleave = new_val

	elif stat == stat_name + ".visible":
		visible = new_val

	elif stat == stat_name + ".scale":
		scale = new_val

	elif stat == stat_name + ".flipper_min":
		flipper_min = new_val


func cleave_check(body):
	if body.team == ball.team:
		return
	if cleave or body.auto_cleave:
		return
	flipper()


func flipper():
	if locked:
		return
	spin_dir *= -1.0
	var speed = max(abs(get_a_velocity()), flipper_min)
	set_a_velocity(spin_dir * speed)
	angulize.emit(spin_dir)


func add_a_velocity(val):
	stat_controller.set_base_stat(stat_name+".angular_velocity",get_a_velocity()+(val*spin_dir))

func _ready():
	if spin_dir==0.0:
		if randf() > 0.5:
			spin_dir = -1.0 
		else:
			spin_dir = 1.0 
	angulize.emit(spin_dir)
	
	connect_signals()
	set_a_velocity(spin_dir * rotation_rate)
	rotation_degrees = randf() * 360
	


func _physics_process(delta):
	if ball.freezed:
		return
	if locked:
		return

	if aiming:
		var dir = Global.dir_closest_ball(ball)
		if dir == Vector2.ZERO:
			dir = Vector2.RIGHT.rotated(rotation)
		rotation = lerp_angle(rotation, dir.angle(), aim_speed)
	else:
		rotation_degrees += angular_velocity

	var target_velocity = spin_dir * rotation_rate
	var newa = move_toward(angular_velocity, target_velocity, normalizer_rate * delta)
	stat_controller.set_base_stat(stat_name+".angular_velocity", newa)


func spin_bounce_boost():
	var speed = max(abs(get_a_velocity()), rotation_rate + bounce_spin_boost)
	set_a_velocity(spin_dir * speed)


func hitstop_effect(truefalse):
	if truefalse:
		prefreeze_a_velocity = angular_velocity
		angular_velocity = 0.0
	else:
		angular_velocity = prefreeze_a_velocity


func get_a_velocity():
	if ball.freezed:
		return prefreeze_a_velocity
	else:
		return angular_velocity


func set_a_velocity(val):
	if locked:
		return
	stat_controller.set_base_stat(stat_name+".angular_velocity", val)

func adjust_a_velocity(val):
	if locked:
		return
	stat_controller.set_base_stat(stat_name+".angular_velocity", val*spin_dir)
