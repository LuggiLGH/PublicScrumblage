extends BehaviourScript

func hit_process(data:Dictionary):
	if data["ATTACKER"]==ball:
		ball.queue_free()
