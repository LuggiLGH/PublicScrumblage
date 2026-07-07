extends BehaviourScript


func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
		
	$AutoAimer.rotation_strength-=delta*1.5
	$AutoAimer.rotation_strength=max($AutoAimer.rotation_strength,0.5)

func hit_process(data):
	var attacker=data["ATTACKER"]
	if attacker==ball:
		ball.queue_free()
