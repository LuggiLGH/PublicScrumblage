extends BehaviourScript
@onready var hit_processor = $"../HitProcessor"
@onready var fire_hitbox = $"../FireHitbox"
signal connected
var fb_dmg=2

func _ready():
	super()
	EventManager._successfully_damaged_.connect(hit_check)

	
	

func hit_check(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==ball:
		StatusEffectManager.set_effect(victim,"BURNING",fb_dmg)
		delete()
		if !victim.is_in_group("Main"):
			return
		connected.emit()
		

func delete():
	ball.queue_free()
