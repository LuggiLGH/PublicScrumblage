extends BehaviourScript
@onready var hit_processor = $"../HitProcessor"
@onready var hitbox = $"../BulletHitbox"
signal connected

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
		
		if victim.is_in_group("AntiInteract"):
			return
		connected.emit()
		
		delete()
		

func delete():
	ball.queue_free()
