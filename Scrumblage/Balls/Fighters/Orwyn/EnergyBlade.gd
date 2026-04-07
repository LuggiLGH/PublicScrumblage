extends BehaviourScript




func hit_process(data):
	
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==ball:
		StatusEffectManager.set_effect(victim,"ELECTRO",2)
		ball.queue_free()
		
	
