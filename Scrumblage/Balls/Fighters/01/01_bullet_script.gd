extends BehaviourScript
@onready var hitbox = $"../Scaler/BulletHitbox"
signal connected

var i_see_you:bool = false



var target_ball = null

var homing_lifetime : float = 1.0

		
func hit_process(data):
	var attacker=data["ATTACKER"]
	if attacker==ball:
		delete()

func delete():
	ball.queue_free()
