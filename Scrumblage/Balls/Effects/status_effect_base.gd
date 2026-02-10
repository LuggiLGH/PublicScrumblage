extends Node
class_name StatusEffect
var counter = 0

func update(value):
	counter=value

func set_target(ball,value):
	ball.tree_exiting.connect(queue_free)

func delete():
	queue_free()
