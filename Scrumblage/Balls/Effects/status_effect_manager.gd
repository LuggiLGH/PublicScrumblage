extends Node

var effect_list = {
	
	"BURNING":preload("res://Balls/Effects/burning.tscn"),
	"ELECTRO":preload("res://Balls/Effects/electrocuted.tscn"),
	"HEALING":preload("res://Balls/Effects/healing.tscn")
}

func create_effect(effected,type,strength:float):
	var effect:StatusEffect = effect_list[type].instantiate()
	add_child(effect)
	effected.defeated.connect(effect.queue_free)
	effect.set_target(effected,strength)
	return effect
