extends Node
class_name StatusEffect

func set_target(ball,value):
	ball.tree_exiting.connect(queue_free)
