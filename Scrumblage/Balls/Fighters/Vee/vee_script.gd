extends Node
@onready var health_manager = $"../HealthManager"
@onready var ball = $".."

var fb_dmg=1
var burning = load("res://Balls/Effects/burning.tscn")

func _ready():
	EventManager._successfully_damaged_.connect(flame_apply)
	health_manager.health_changed.connect(update_scale)
	
func flame_apply(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==ball:
		var bu = StatusEffectManager.create_effect(victim,burning)
		bu.burn(victim,fb_dmg)

func update_scale(value):
	health_manager.health=value
	fb_dmg=int(1+5*health_scale())

func health_scale():
	return health_manager.health/100.0
