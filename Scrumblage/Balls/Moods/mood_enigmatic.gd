extends Mood
var poof = load("res://Balls/Moods/MoodAssets/enigmatic_poof.tscn")
var resource = load("res://Balls/Moods/MoodAssets/Enigmatic.png")
var exit_position: Vector2
var exit_direction: Vector2
var count = 8

func behaviour():
	if super():
		return
	ball.bounce.emit()
	PopUpManager.emote_effect(ball, resource, scaled_offset())

	var start = ball.global_position
	calc_loop(start, Global.get_random_direction(), count)
	await get_tree().physics_frame

	spawn_poof(start)
	spawn_poof(exit_position)

	ball.global_position = exit_position
	SoundQueue.play("res://Assets/tboi-repentance-sound-teleport-uc-0-azw.wav", 1, 0.7)

func spawn_poof(pos: Vector2):
	var instance = poof.instantiate()
	get_tree().current_scene.add_child(instance)
	instance.global_position = pos
	instance.emitting=true
	await get_tree().create_timer(2).timeout
	instance.queue_free()

func calc_loop(_position: Vector2, direction: Vector2, count: int):
	var space = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(
		_position,
		_position + direction * 1500
	)
	query.collision_mask = (1 << 16) | (1 << 0)	# layers 17 and 1

	var result = space.intersect_ray(query)

	if result:
		var hit_point: Vector2 = result.position
		var normal: Vector2 = result.normal

		var to_center = _position.direction_to(Global.center)
		var wall_bias = abs(normal.dot(to_center))
		var offset_strength = 12.0 * wall_bias
		hit_point += to_center * offset_strength
		
		var calc_dist = _position.distance_to(hit_point)
		var new_dir = direction.bounce(normal).normalized()

		count -= 1
		if count >= 0:
			calc_loop(hit_point, new_dir, count)
		else:
			print("end")
			exit_position = _position + direction * (calc_dist * randf())
			exit_direction = Global.get_random_direction()
	else:
		exit_position = _position + direction * 1500
		exit_direction = direction
