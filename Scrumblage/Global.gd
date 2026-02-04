extends Node


var center :Vector2
func dir_closest_ball(ball,smart=false):
	var group = get_tree().get_nodes_in_group("Balls")
	group.erase(ball)

	if group.is_empty():
		return Vector2.ZERO

	var closest = null
	var closest_dist = INF

	for b in group:
		if b.team == ball.team:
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
