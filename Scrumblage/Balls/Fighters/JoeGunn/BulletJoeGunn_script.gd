extends BehaviourScript
@onready var hitbox = $"../BulletHitbox"
signal connected
var fb_dmg=2
var meter_gain :float = 6.5
func _ready():
	super()
	ball.bounce_wall.connect(bounced.unbind(1))
var bcount=2
func bounced():
	bcount-=1
	if bcount==0:
		ball.set_wall_collide(false)
	

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==ball:
		delete()
		if !victim.is_in_group("AntiInteract"):
			connected.emit(meter_gain*victim.get_value_scale())
			
		
		

func delete():
	ball.queue_free()
