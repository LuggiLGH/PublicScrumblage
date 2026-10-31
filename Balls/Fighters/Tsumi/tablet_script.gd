extends BehaviourScript

var tsumi:BehaviourScript


func hit_thing(data):
	return
	var attacker = data.get("ATTACKER",null)
	var victim = data.get("VICTIM",null)
	if victim.is_in_group("AntiInteract"):
		return
	
	if attacker==ball:
		tsumi.set_count(tsumi.count+1*victim.get_value_scale())
	return
