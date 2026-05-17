extends BehaviourScript
@onready var default: Node2D = $"../Visuals/Default"
var awoken = false
var b_scale :float= 0.01
@export var thrown_velocity:float=700
@export var bounce_to_enemy:bool=false
@export var damage:float=5
@export var crit:bool=false
func _ready():
	super()
	ball.bounce_wall.connect(bounced.unbind(1))
	await delay(30)
	if !awoken:
		queue_free()
	

func bounced():
	sc.set_base_stat("Ball.wall_collide",false)
	if bounce_to_enemy:
		await get_tree().physics_frame
		ball.set_velocity(Global.dir_closest_ball(ball,ball.get_velocity().normalized())*700)
	
func grabbed():
	default.set_visual("Awaken")
	awoken=true
	ball.set_collision_layer_value(2,true)
	sc.set_base_stat("Ball.ball_collide",false)
	sc.set_base_stat("Ball.mass",2)
	sc.set_base_stat("Ball.velocity",thrown_velocity)

func thrown():
	sc.set_base_stat("Ball.wall_collide",true)
	sc.set_base_stat("ContactDamager.enabled",true)
	sc.set_base_stat("ContactDamager.contact_damage",damage)
	await delay(0.1)
	sc.set_base_stat("Ball.ball_collide",true)
	if crit:
		sc.set_base_stat("ContactDamager.crit_chance",1)
		
	
func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	if b_scale<0.9:
		b_scale=min(0.9,b_scale+delta*3)
		sc.set_base_stat("Ball.ball_scale",b_scale)
