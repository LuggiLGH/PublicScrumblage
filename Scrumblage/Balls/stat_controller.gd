extends Node
class_name StatController
signal stat_changed(stat_name, value)

var base_stats := {}
var modifiers := {}
var final_stats := {} 

enum ModType { ADD, MUL , OVERRIDE}

class Modifier:
	var type : int
	var value 
	var id : String

	func _init(_type, _value, _id):
		type = _type
		value = _value
		id = _id

func add_modifier(stat: String, type: int, value, id: String):
	if not modifiers.has(stat):
		modifiers[stat] = []

	modifiers[stat].append(Modifier.new(type, value, id))
	recalculate(stat)


func remove_modifier(id: String):
	for stat in modifiers.keys():
		var arr = modifiers[stat]
		for i in range(arr.size() - 1, -1, -1):
			if arr[i].id == id:
				arr.remove_at(i)
		recalculate(stat)

func recalculate(stat: String):
	var base = base_stats.get(stat, null)
	var add = 0.0
	var mul = 1.0
	if base==null:
		return
	if typeof(base) == TYPE_INT or typeof(base) == TYPE_FLOAT  or typeof(base) == TYPE_VECTOR2:
		if typeof(base) == TYPE_VECTOR2:
			add = Vector2(0,0)
			mul = Vector2(1,1)
		var modifiers=modifiers.get(stat,null)
		if modifiers!=null:
			for mod in modifiers:
				match mod.type:
					ModType.ADD:
						add += mod.value
					ModType.MUL:
						mul *= mod.value
						
					ModType.OVERRIDE:
						
						mul = mod.value
		
		var final_value = (base + add) * mul
		if typeof(base) == TYPE_INT:
			final_value=int(final_value)
		final_stats[stat] = final_value
		stat_changed.emit(stat, final_value)
		
	elif typeof(base) == TYPE_BOOL:
		var modifiers=modifiers.get(stat,null)
		var final_value = base
		if modifiers!=null:
			for mod in modifiers:
				final_value = mod.value
		final_stats[stat] = final_value
		stat_changed.emit(stat, final_value)
		
	
func set_base_stat(stat, value):
	base_stats[stat] = value
	recalculate(stat)

func get_stat(stat: String):
	return final_stats.get(stat, base_stats.get(stat))
