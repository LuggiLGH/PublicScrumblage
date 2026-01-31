extends Mood

@export var rotater:Rotater
var trigger_time

@onready var resource = load("res://Assets/image (1).png")

func _ready():
	trigger_behaviour.connect(behaviour)


func behaviour():
	trigger_time=Time.get_ticks_usec()
	var tracktime=trigger_time
	await get_tree().create_timer(0.4+0.2*randf()).timeout
	if tracktime!=trigger_time:
		return
	var speed = ball.get_velocity().length() + 45
	ball.set_velocity( Vector2.RIGHT.rotated(randf() * TAU) * speed)
	if rotater:
		rotater.spin_bounce_boost()
	PopUpManager.emote_effect(ball,resource,effect_offset)
