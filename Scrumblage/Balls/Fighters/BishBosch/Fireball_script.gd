extends BehaviourScript
@onready var hit_processor = $"../HitProcessor"
@onready var fire_hitbox = $"../FireHitbox"
signal connected
var fb_dmg=2

func _ready():
	super()
	EventManager._successfully_damaged_.connect(hit_check)

	
	

func hit_check(data):
	var fireball_meter:float=50
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==ball:
		StatusEffectManager.set_effect(victim,"BURNING",fb_dmg)
		delete()
		if !victim.is_in_group("Main"):
			connected.emit(fireball_meter*Global.ALT_SCALE)
			return
		connected.emit(fireball_meter)
		

func delete():
	ball.queue_free()
