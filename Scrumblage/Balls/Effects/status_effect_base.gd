extends Node
class_name StatusEffect
var counter = 0

func update(value)->StatusEffect:
	counter=value
	return self
	

func check_apply(ball)->bool:
	if ball.is_in_group("AntiStatus"):
		return false
	return true
	
	
func set_target(ball,value):
	ball.tree_exiting.connect(queue_free)

func delete():
	queue_free()
