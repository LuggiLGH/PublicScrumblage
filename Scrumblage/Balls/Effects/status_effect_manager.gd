extends Node

var effect_list = {
	"BURNING":preload("res://Balls/Effects/Burning/burning.tscn"),
	"FREEZE":preload("res://Balls/Effects/Freeze/freeze.tscn"),
	"TOXIC":preload("res://Balls/Effects/Toxic/toxic.tscn"),
	"ELECTRO":preload("res://Balls/Effects/Electrocute/electrocuted.tscn"),
	"HEALING":preload("res://Balls/Effects/Healing/healing.tscn"),
	"SLEEPING":preload("res://Balls/Effects/Sleeping/sleeping.tscn"),
	"MARKEDFORDEATH":preload("res://Balls/Effects/MFD/marked_for_death.tscn"),
	"COMBO":preload("res://Balls/Effects/Combo/combo.tscn"),
	"PETRIFY":preload("res://Balls/Effects/Petrify/petrify.tscn"),
	"SPOOKED":preload("res://Balls/Effects/Spooked/spooked.tscn")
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
		var val =  _create_effect(ball,type,strength)
		delay_emit({"VICTIM":ball,"EFFECT":type,"STRENGTH":strength})
		return val
	else:
		var val = _efct.update(strength)
		delay_emit({"VICTIM":ball,"EFFECT":type,"STRENGTH":strength})
		return val


func delay_emit(data):
	await get_tree().process_frame
	EventManager.status_effected.emit(data)

func _create_effect(ball:BallBodyBase,type:String,strength:float):
	var effect:StatusEffect = effect_list[type].instantiate()
	if effect.check_apply(ball)==false:
		return null
	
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
	EventManager.status_effected.emit({"VICTIM":ball,"EFFECT":type,"STRENGTH":-1})
	return
	
