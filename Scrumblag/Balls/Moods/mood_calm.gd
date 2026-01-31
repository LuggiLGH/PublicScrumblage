extends Mood

@export var rotater:Rotater
var trigger_time

@onready var resource = load("res://Assets/serious.png")

func _ready():
	trigger_behaviour.connect(behaviour)


func behaviour():
	trigger_time=Time.get_ticks_usec()
	var tracktime=trigger_time
	await get_tree().create_timer(0.4+0.2*randf()).timeout
	if tracktime!=trigger_time:
		return
	
	var dir_to_center = ball.global_position.direction_to(Global.center)

	var speed = (ball.get_velocity().length())
	
	ball.set_velocity( dir_to_center * speed)
	if rotater:
		rotater.spin_bounce_boost()
	PopUpManager.emote_effect(ball,resource,effect_offset)
