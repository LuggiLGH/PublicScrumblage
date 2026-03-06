extends BehaviourScript
@onready var hitbox = $"../BulletHitbox"
signal connected
var fb_dmg=2
var meter_gain :float = 6.5
func _ready():
	super()
	EventManager._successfully_damaged_.connect(hit_check)
	await STimer.delay(0.1)
	ball.bounce_wall.connect(bounced.unbind(1))
	
func bounced():
	ball.set_collision_mask_value(1,false)

func hit_check(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==ball:
		delete()
		if !victim.is_in_group("Main"):
			if !victim.is_in_group("AntiInteract"):
				connected.emit(meter_gain*Global.ALT_SCALE)
				
			return
		connected.emit(meter_gain)
		

func delete():
	ball.queue_free()
