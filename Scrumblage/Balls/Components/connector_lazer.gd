extends ShapeCast2D
var ball:BallBodyBase
var ball_2:BallBodyBase
var active=false
@export var id:String = ""
@export var line_2d :Line2D
var ignore_tick:Dictionary={}
@export var tick_wait:float=0.125

@export var hitstop_override:float=0.01
@export var knockback:float=0.3
@export var dir_modifier:int=1

func toggle(truefalse):
	line_2d.visible=truefalse
	active=truefalse
	
	

	

func set_wall(eball,turret1):
	ball=eball
	ball_2=turret1
	
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	if !is_instance_valid(ball) or !is_instance_valid(ball_2):
		toggle(false)
		queue_free()
		return
	
	if !active:
		return
		
	force_shapecast_update()
	for i in range(get_collision_count()):
		if ignore_tick.get(i,0.0)>0.0:
			continue
		
		if get_collider(i).dodges(ball):
			ignore_tick[get_collider(i)]=Global.DODGE_DURATION
			continue
		ignore_tick[i]=tick_wait
		tick_to_damage(get_collider(i))
	
	
	for i in ignore_tick.keys():
		ignore_tick[i]=ignore_tick[i]-delta
		if ignore_tick[i]<=0:
			ignore_tick.erase(i)





	var p1 = ball.global_position 
	var p2 = ball_2.global_position 
	
	line_2d.clear_points()
	line_2d.add_point(p1)
	line_2d.add_point(p2)
	
	global_position= p1
	target_position=to_local(p2)

func tick_to_damage(body):
	if body is BallBodyBase and body!=ball:
		if body.team==ball.team:
			return
		if !is_instance_valid(ball) or !is_instance_valid(ball_2):
			return
		var dir = get_knockback_dir(ball.global_position,ball_2.global_position,body.global_position)

		var data_dict={"DAMAGE":1,
			"ATTACKER":ball,
			"VICTIM":body,
			"HITSTOP_OVERRIDE":hitstop_override,
			"TYPE":"LAZER",
			"ID":id,
			"KNOCKBACK":knockback,
			"DIRECTION":dir_modifier * ball.global_position.direction_to(ball_2.global_position)}
		#print(-t1.global_position.direction_to(t2.global_position))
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
