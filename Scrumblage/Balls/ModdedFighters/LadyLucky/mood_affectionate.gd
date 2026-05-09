extends Mood
var resource = load("res://Balls/ModdedFighters/LadyLucky/affectionate.png")
@export var target:BallBodyBase

func behaviour():
	if super():
		return
	if !is_instance_valid(target):
		return
	ball.bounce.emit()
	var dir = ball.global_position.direction_to(target.global_position)
	PopUpManager.emote_effect(ball,resource,scaled_offset())
	if dir == Vector2.ZERO:
		return
	
	ball.set_velocity(dir*(ball.get_velocity().length()+65))

		
