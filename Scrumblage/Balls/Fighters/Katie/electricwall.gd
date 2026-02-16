extends Area2D
var t1
var t2
var ball
var active=false
@export var collision:CollisionShape2D
var segment
@export var line_2d :Line2D

func toggle(truefalse):
	line_2d.visible=truefalse
	$CollisionShape2D.disabled=!truefalse

func _ready():
	$CollisionShape2D.shape = $CollisionShape2D.shape.duplicate()
	segment = collision.shape

func set_wall(eball,turret1,turret2):
	ball=eball
	t1=turret1
	t2=turret2
	active=true
	
func _physics_process(delta):
	if !active or segment==null:
		return
	if !is_instance_valid(t1) or !is_instance_valid(t2):
		active=false
		queue_free()
		return


	var dir = t1.global_position.direction_to(t2.global_position)

	var p1 = t1.global_position + dir * 25
	var p2 = t2.global_position - dir * 25
	
	line_2d.clear_points()
	line_2d.add_point(p1)
	line_2d.add_point(p2)
	
	segment.a = to_local(p1)
	segment.b = to_local(p2)

func _on_body_entered(body):
	if body is BallBodyBase and body!=ball:
		if body.team==ball.team:
			return
		if !is_instance_valid(t1) or !is_instance_valid(t2):
			return
		var dir = get_knockback_dir(t1.global_position,t2.global_position,body.global_position)

		var data_dict={"DAMAGE":3,
			"VICTIM":body,
			"KNOCKBACK":100,
			"DIRECTION":dir,
			"HITSTOP_OVERRIDE":0.01,
			"TYPE":"LAZER",
			"ID":"LAZERWALL"}
		EventManager.hit.emit(data_dict)
		#


func get_knockback_dir(point_a: Vector2, point_b: Vector2, obj_pos: Vector2) -> Vector2:
	# Laser direction
	var laser_vec = point_b - point_a
	
	# Project object onto the line (0–1 means inside the segment)
	var t = (obj_pos - point_a).dot(laser_vec) / laser_vec.length_squared()
	t = clamp(t, 0.0, 1.0)

	# Closest point on the segment
	var closest = point_a + laser_vec * t

	# Direction away from laser line
	var knock_dir = (obj_pos - closest).normalized()

	return knock_dir
