extends BehaviourScript
@onready var hitbox = $"../BulletHitbox"
signal connected
var fb_dmg=2
var meter_gain :float = 6.5
var bounce_count=1
func _ready():
	super()
	if ball.skin == "Halloween":
		$"../Visuals/TeamColor".position.y = -0.869
		$"../Visuals/TeamColor".scale = Vector2(1.116, 1.04)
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
		if !victim.is_in_group("AntiInteract"):
			connected.emit(meter_gain*victim.get_value_scale())
			
		

func delete():
	ball.queue_free()
