extends Node
class_name GlobalTimer
var timerling = preload("res://timerling.gd")

func delay(seconds: float) -> void:
	var new_timer = timerling.new()
	new_timer.goal_time=seconds
	add_child(new_timer)
	await new_timer.tree_exited
	return
