extends BehaviourScript
@onready var hit_processor = $"../HitProcessor"
@onready var weapon_hitbox = $"../WeaponHitbox"
signal connected

func _ready():
	super()
	await get_tree().create_timer(0.1).timeout
	ball.bounce_wall.connect(bounced.unbind(1))
	ball.set_collision_layer_value(3,true)
	sc.set_base_stat("Hitbox.active",true)
	
var bounce_count=1
func bounced():
	bounce_count-=1
	if bounce_count<=0:
		
		ball.set_wall_collide(false)
		
		
func hit_process(data):
	if ball.visible==false:
		return
	var fireball_meter:float=50
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var critted = data["CRIT"]
	
	if attacker==ball:
		victim.set_velocity(victim.get_velocity().normalized()*victim.get_velocity()/3.0)
		delete()
		

func delete():
	ball.visible=false
	#await get_tree().create_timer(1.0).timeout
	ball.queue_free()
