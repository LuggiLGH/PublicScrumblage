extends Node2D
class_name Mood

@export var ball:BallBodyBase
@export var trigger_chance:float=0.2
@export var effect_offset:float=80
var stat_controller:StatController
var e_time:int
signal trigger_behaviour
signal emote_signal

func _enter_tree():
	ball.bounce_wall.connect(bounce_modify)
	stat_controller=ball.stat_controller
	stat_controller.stat_changed.connect(update_stats)
	
	stat_controller.set_base_stat("Mood.trigger_chance",trigger_chance)

func update_stats(stat_name,new_val):
	match stat_name:
		"Mood.trigger_chance":
			trigger_chance=new_val
	
func bounce_modify():
	if randf()<trigger_chance:
		trigger_behaviour.emit()
		
