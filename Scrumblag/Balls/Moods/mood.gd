extends Node2D
class_name Mood

@export var ball:BallBodyBase
@export var trigger_chance:float=0.2
@export var effect_offset:float=80
var e_time:int
signal trigger_behaviour
signal emote_signal

func _enter_tree():
	ball.bounce_wall.connect(bounce_modify)

	
func bounce_modify():
	if randf()<trigger_chance:
		trigger_behaviour.emit()
		
