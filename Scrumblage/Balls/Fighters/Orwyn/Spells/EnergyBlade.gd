extends BehaviourScript




func hit_process(data):
	
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var id = data["ID"]
	if attacker==ball and id == "EBlade":
		StatusEffectManager.set_effect(ball,victim,"INSTASHOCK",2)
		StatusEffectManager.set_effect(ball,victim,"ELECTRO",1)
		ball.queue_free()
		
	
