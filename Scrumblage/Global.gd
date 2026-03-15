extends Node
const ALT_SCALE:float=0.25
signal s_move
var center :Vector2
var team_fight=false
signal quake_trigger
var team_names = {
	["res://Balls/Fighters/Vee/ball_vee.tscn","res://Balls/Fighters/Mandalyn/ball_mandalyn.tscn"]:"FISTERSISTERS"
	
	
}

func special_move(ball:BallBodyBase,graphic:Texture=load("res://Assets/testgraphic.png"),special_name:String="res://Sounds/SpecialNames/Special_Hiro.wav"):
	SoundQueue.play("res://Sounds/synth-stab-battle.wav")
	s_move.emit(ball.global_position)
	await get_tree().create_timer(0.65)
	SoundQueue.play(special_name)

func rotate_to(rotater:Rotater,target_angle: float, duration: float):
	var start_angle = rotater.rotation
	var tween = create_tween()
	tween.tween_method(
		func(t):
			if !is_instance_valid(rotater):
				return
			rotater.rotation = lerp_angle(start_angle, target_angle, t),
		0.0,
		1.0,
		duration
	)

func can_act(ball:BallBodyBase):
	if !is_instance_valid(ball):
		return false
	return ball.enabled
		

func dir_closest_ball(ball,smart=false):
	if get_tree()==null:
		return Vector2.ZERO
	var group = get_tree().get_nodes_in_group("Main").duplicate()
	group.erase(ball)

	if group.is_empty():
		return Vector2.ZERO
	var closest = null
	var closest_dist = INF

	for b:BallBodyBase in group:
		if b.team == ball.team or b.is_in_group("Invisible")or b.is_in_group("Petrified") or b.enabled==false:
			continue

		var d = ball.global_position.distance_to(b.global_position)
		if d < closest_dist:
			closest_dist = d
			closest = b

	if closest == null:
		return Vector2.ZERO

	var future_pos = closest.global_position
	if smart:
		future_pos += closest.get_velocity() * 0.15
	return ball.global_position.direction_to(future_pos)

func array_unique(array: Array) -> Array:
	var unique: Array = []

	for item in array:
		if not unique.has(item):
			unique.append(item)

	return unique

func get_random_direction() -> Vector2:
	var dir = Vector2(
		randf_range(-1.0, 1.0),
		randf_range(-1.0, 1.0)
	)
	
	return dir.normalized()
