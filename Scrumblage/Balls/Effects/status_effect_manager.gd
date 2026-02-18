extends Node



var effect_list = {
	"BURNING":preload("res://Balls/Effects/burning.tscn"),
	"TOXIC":preload("res://Balls/Effects/toxic.tscn"),
	"ELECTRO":preload("res://Balls/Effects/electrocuted.tscn"),
	"HEALING":preload("res://Balls/Effects/healing.tscn"),
	"SLEEPING":preload("res://Balls/Effects/sleeping.tscn"),
	"MARKEDFORDEATH":preload("res://Balls/Effects/MFD/marked_for_death.tscn"),
	"COMBO":preload("res://Balls/Effects/Combo/combo.tscn")
}

var effected = {
	#"BALL" : {"BURNING":null}
}

func get_effects(ball:BallBodyBase)->Dictionary:
	var assigned_effects:Dictionary = effected.get(ball,{})
	var e_list = {}
	for i in assigned_effects.keys():
		var _effect = assigned_effects.get(i,null)
		if _effect!=null:
			e_list[i] = _effect
	return e_list

func set_effect(ball:BallBodyBase,type:String,strength:float):
	var _effects = get_effects(ball)
	var _efct = _effects.get(type,null)
	if _efct == null:
		_create_effect(ball,type,strength)
	else:
		_efct.update(strength)

func _create_effect(ball:BallBodyBase,type:String,strength:float):
	var effect:StatusEffect = effect_list[type].instantiate()
	add_child(effect)
	ball.defeated.connect(effect.queue_free)
	effect.tree_exiting.connect(_remove_thing.bind(ball,type))

	if !effected.has(ball):
		effected[ball] = {}
	effected[ball][type] = effect
	effect.set_target(ball,strength)
	return effect

func remove_status(ball:BallBodyBase,type:String):
	var e_list:Dictionary = effected.get(ball,{})
	if e_list.size()==0:
		return
	var status:StatusEffect = e_list.get(type,null)
	if status==null:
		return
	status.queue_free()

func _remove_thing(ball,type:String):
	var e_list:Dictionary = effected.get(ball,{})
	if e_list.size()==0:
		return
	e_list.erase(type)
	return
	
