extends Node
class_name StatController

signal stat_changed(stat_name, value)

var base_stats := {}
var modifiers := {}
var final_stats := {}
var stat_aliases := {} # stat -> [aliases]

enum ModType { ADD, MUL, OVERRIDE }

class Modifier:
	var type : int
	var value
	var id : String

	func _init(_type, _value, _id):
		type = _type
		value = _value
		id = _id

# ------------------------
# Alias System
# ------------------------

func add_alias(stat: String, alias: String):
	if not stat_aliases.has(stat):
		stat_aliases[stat] = []
	
	if alias not in stat_aliases[stat]:
		stat_aliases[stat].append(alias)

# ------------------------
# Modifiers
# ------------------------

func add_modifier(stat: String, type: int, value, id: String):
	_apply_modifier(stat, type, value, id)

	# Apply to aliased stats
	for s in base_stats.keys():
		if stat_aliases.has(s) and stat in stat_aliases[s]:
			_apply_modifier(s, type, value, id)

func _apply_modifier(stat: String, type: int, value, id: String):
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

# ------------------------
# Calculation
# ------------------------

func recalculate(stat: String):
	var base = base_stats.get(stat, null)
	if base == null:
		return

	var add = 0.0
	var mul = 1.0

	if typeof(base) == TYPE_VECTOR2:
		add = Vector2(0, 0)
		mul = Vector2(1, 1)

	if typeof(base) == TYPE_INT or typeof(base) == TYPE_FLOAT or typeof(base) == TYPE_VECTOR2:
		var mods = modifiers.get(stat, null) # FIXED shadowing bug

		if mods != null:
			for mod in mods:
				match mod.type:
					ModType.ADD:
						add += mod.value
					ModType.MUL:
						mul *= mod.value
					ModType.OVERRIDE:
						mul = mod.value

		var final_value = (base + add) * mul

		if typeof(base) == TYPE_INT:
			final_value = int(final_value)

		final_stats[stat] = final_value
		stat_changed.emit(stat, final_value)

	elif typeof(base) == TYPE_BOOL:
		var mods = modifiers.get(stat, null)

		var final_value = base
		if mods != null:
			for mod in mods:
				final_value = mod.value

		final_stats[stat] = final_value
		stat_changed.emit(stat, final_value)

# ------------------------
# Base Stats
# ------------------------

func set_base_stat(stat, value):
	var is_new = not base_stats.has(stat)
	base_stats[stat] = value
	
	if is_new:
		var parts = stat.split(".")
		if parts.size() == 2:
			var instance = parts[0]
			var stat_name = parts[1]
			var type = instance.rstrip("0123456789")
			var group_stat = type + "." + stat_name
			
			add_alias(stat, group_stat)

	recalculate(stat)

func get_stat(stat: String):
	return final_stats.get(stat, base_stats.get(stat))
