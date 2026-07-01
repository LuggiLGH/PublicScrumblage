extends Node

@export var enabled:bool=false
var data:Dictionary = {}


func _ready() -> void:
	if enabled:
		EventManager.won.connect(output_data)
		EventManager._successfully_damaged_.connect(register_damage)

func register_damage(_data):
	if !enabled:
		return
	var attacker=_data["ATTACKER"]
	var victim = _data["VICTIM"]
	var dmg = _data["DAMAGE"]
	if !attacker:
		return
	if victim.is_in_group("AntiInteract"):
		return
	if !attacker.is_in_group("Main"):
		return
		
	data[victim.name] = data.get(victim.name, 0) + dmg

func output_data():
	return
	print(data)
	for i in data.keys():
		print(str(i) + " : " + str(data[i]) + "dmg")
	data.clear()
