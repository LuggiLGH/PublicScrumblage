extends Node


func create_effect(effected,resource):
	var effect = resource.instantiate()
	add_child(effect)
	effected.defeated.connect(effect.queue_free)
	return effect
