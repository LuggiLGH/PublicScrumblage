extends Mood
const resource = preload("uid://dtxhpu4i6bt7w")


func behaviour():
	if super():
		return
	
	var closest=null
	for trident in %XebScript.spawn_list:
		if closest==null:
			closest=trident
		elif trident.global_position.distance_to($"..".global_position) < closest.global_position.distance_to($"..".global_position):
			closest=trident
	
	if closest==null:
		return
	
	ball.bounce.emit()
	var dir = $"..".global_position.direction_to(closest.global_position)
	PopUpManager.emote_effect(ball,resource,scaled_offset())
	if dir == Vector2.ZERO:
		return
	
	ball.set_velocity(dir*(ball.get_velocity().length()+65))
