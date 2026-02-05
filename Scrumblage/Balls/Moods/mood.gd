extends Node2D
class_name Mood
@export var disabled:bool=false
@export var ball:BallBodyBase
@export var trigger_chance:float=0.2
@export var effect_offset:float=80
var stat_controller:StatController
var e_time:int
signal trigger_behaviour
signal emote_signal
var tick_check=0.0

func _enter_tree():
	ball.bounce_wall.connect(bounce_modify.unbind(1))
	stat_controller=ball.stat_controller
	stat_controller.stat_changed.connect(update_stats)
	
	stat_controller.set_base_stat("Mood.trigger_chance",trigger_chance)
	stat_controller.set_base_stat("Mood.disabled",disabled)

func update_stats(stat_name,new_val):
	match stat_name:
		"Mood.disabled":
			disabled=new_val
		"Mood.trigger_chance":
			trigger_chance=new_val

func _physics_process(delta):
	tick_check=min(60,tick_check+1)

func bounce_modify():
	if randf()<trigger_chance and disabled==false and tick_check ==60:
		trigger_behaviour.emit()
		tick_check=0.0
		
