extends Node
@onready var fireball = $".."
@onready var hit_processor = $"../HitProcessor"
@onready var fire_hitbox = $"../FireHitbox"
signal connected
var fb_dmg=2
var burning = load("res://Balls/Effects/burning.tscn")

func _ready():
	EventManager._successfully_damaged_.connect(hit_check)
	fireball.bounce.connect(delete)
	fire_hitbox.hit_hitbox_emit.connect(hit_weapon)
	
	
func hit_weapon(weap):
	if weap.ball.team!=fireball.team:
		delete()

func hit_check(data):
	
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==fireball:
		var burning = StatusEffectManager.create_effect(victim,burning)
		connected.emit()
		burning.burn(victim,fb_dmg)
		delete()
		

func delete():
	fireball.queue_free()
