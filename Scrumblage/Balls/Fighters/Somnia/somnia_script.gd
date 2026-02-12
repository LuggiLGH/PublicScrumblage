extends BehaviourScript
func _ready():
	super()
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	StatusEffectManager.set_effect(ball,"SLEEPING",9)
