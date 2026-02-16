extends BehaviourScript
@onready var hit_processor = $"../HitProcessor"
@onready var hitbox = $"../BulletHitbox"
signal connected
var fb_dmg=2
var burning = load("res://Balls/Effects/burning.tscn")

func _ready():
	super()
	EventManager._successfully_damaged_.connect(hit_check)
	ball.bounce_wall.connect(bounced.unbind(1))
	
func bounced():
	ball.set_collision_mask_value(1,false)

func hit_check(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==ball:
		delete()
		if !victim.is_in_group("Main"):
			return
		connected.emit()
		StatusEffectManager.set_effect(victim,"MARKEDFORDEATH",1)
		

func delete():
	ball.queue_free()
