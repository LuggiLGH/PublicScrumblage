extends Node
@onready var fireball = $".."
@onready var hit_processor = $"../HitProcessor"
@onready var fire_hitbox = $"../FireHitbox"
signal connected
var fb_dmg=2

func _ready():
	EventManager._successfully_damaged_.connect(hit_check)

	
	

func hit_check(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==fireball:
		var burning = StatusEffectManager.create_effect(victim,"BURNING")
		connected.emit()
		burning.burn(victim,fb_dmg)
		delete()
		

func delete():
	fireball.queue_free()
