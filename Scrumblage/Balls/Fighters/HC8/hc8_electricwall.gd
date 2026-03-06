extends ShapeCast2D
var t1
var t2
var ball
var active=false
@export var line_2d :Line2D

var tick_delay=0.2
var counter = 0.0

func toggle(truefalse):
	line_2d.visible=truefalse
	active=truefalse
	


func set_wall(eball,turret1):
	ball=eball
	t1=eball
	t2=turret1
	
func _physics_process(delta):
	if !is_instance_valid(t1) or !is_instance_valid(t2):
		active=false
		queue_free()
		return
	
	if !active:
		return
	counter+=delta
	if counter>=tick_delay:
		force_shapecast_update()
		for i in range(get_collision_count()):
			tick_to_damage(get_collider(i))
		counter=0.0


	var p1 = t1.global_position 
	var p2 = t2.global_position 
	
	line_2d.clear_points()
	line_2d.add_point(p1)
	line_2d.add_point(p2)
	
	global_position= p1
	target_position=to_local(p2)

func tick_to_damage(body):
	if body is BallBodyBase and body!=ball:
		if body.team==ball.team:
			return
		if !is_instance_valid(t1) or !is_instance_valid(t2):
			return
		var dir = get_knockback_dir(t1.global_position,t2.global_position,body.global_position)

		var data_dict={"DAMAGE":1,
			"VICTIM":body,
			"HITSTOP_OVERRIDE":0.01,
			"TYPE":"LAZER",
			"ID":"LAZERWALL"}
			
		StatusEffectManager.set_effect(body,"ELECTRO",1)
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
