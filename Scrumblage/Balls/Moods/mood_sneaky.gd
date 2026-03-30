extends Mood
@export var aggress:bool=false
var trigger_time

@onready var resource = load("res://Balls/Moods/MoodAssets/Sneaky.png")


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
	var dir = Global.dir_closest_ball(ball)
	PopUpManager.emote_effect(ball,resource,effect_offset)
	if dir == Vector2.ZERO:
		return
		
	if !aggress:
		dir*=-1
	ball.set_velocity(dir*(ball.get_velocity().length()+45))

		
