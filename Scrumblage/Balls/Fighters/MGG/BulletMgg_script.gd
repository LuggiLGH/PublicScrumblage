extends BehaviourScript
@onready var hitbox = $"../BulletHitbox"
signal connected
var fb_dmg=2
var meter_gain :float = 6.5
var bounce_count=1
func _ready():
	super()
	ball.bounce_wall.connect(bounced.unbind(1))
	
func bounced():
	bounce_count-=1
	if bounce_count<=0:
		ball.set_wall_collide(false)

func hit_process(data):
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
