extends BehaviourScript
@onready var hitbox = $"../Scaler/BulletHitbox"
signal connected

var i_see_you:bool = false

var bounce_count = 2


var target_ball = null

var homing_lifetime : float = 1.0

func _ready():
	super()
	ball.bounce_wall.connect(bounced.unbind(1))
	
		
func bounced():
	bounce_count-=1
	if bounce_count<=0:
		ball.set_wall_collide(false)

		
func hit_process(data):
	var attacker=data["ATTACKER"]
	if attacker==ball:
		delete()

func delete():
	ball.queue_free()
