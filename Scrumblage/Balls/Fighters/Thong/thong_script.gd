extends Node
@onready var ball = $".."


var electro = load("res://Balls/Effects/electrocuted.tscn")

func _ready():
	EventManager._successfully_damaged_.connect(hit_check)


func hit_check(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var critcheck = data["CRIT"]
	if attacker==ball:
		var electro_status = StatusEffectManager.create_effect(victim,electro)
		var str=3
		if critcheck:
			str=9
		electro_status.electrocute(victim,str)
