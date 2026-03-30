extends Mood

var trigger_time

@onready var resource = load("res://Balls/Moods/MoodAssets/Centered.png")

func _ready():
	trigger_behaviour.connect(behaviour)


func behaviour():
	trigger_time=Time.get_ticks_usec()
	var tracktime=trigger_time
	await STimer.delay(0.3+0.3*randf())
	if !Global.can_act(ball):
		return
	if tracktime!=trigger_time:
		return
	
	ball.bounce.emit()
	var dir_to_center = ball.global_position.direction_to(Global.center)

	var speed = (ball.get_velocity().length())
	
	ball.set_velocity( dir_to_center * speed)

	PopUpManager.emote_effect(ball,resource,scaled_offset())

func scaled_offset():
	return effect_offset*ball.ball_scale
