extends Mood

var trigger_time

@onready var resource = load("res://Balls/Moods/MoodAssets/Thinker.png")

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
	var speed = (ball.get_velocity().normalized())
	
	ball.set_velocity( speed)

	PopUpManager.emote_effect(ball,resource,effect_offset)
