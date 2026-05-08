extends BehaviourScript
@onready var hit_processor = $"../HitProcessor"
@onready var fire_hitbox = $"../FireHitbox"
signal connected
var fb_dmg=2

func _ready():
	super()

	
	

func hit_process(data):
	var fireball_meter:float=50
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==ball:
		StatusEffectManager.set_effect(victim,"BURNING",fb_dmg,{"SOURCE":ball})
		delete()
		
		connected.emit(fireball_meter*victim.get_value_scale())
		
		

func delete():
	ball.queue_free()
