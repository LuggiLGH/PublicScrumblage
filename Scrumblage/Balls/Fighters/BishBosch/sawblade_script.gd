extends BehaviourScript
var max_scale=2.5
var slow_velocity=100
var triggered_velocity=1250
var enabled=false
var bounce_amount=5
var target_size:float=1.0
var follow_size:float=1.0

func _ready():
	super()
	
	ball.bounce_wall.connect(bounce.unbind(1))
	

func bounce():
	bounce_amount-=1
	if bounce_amount<=0 and enabled==false:
		switch_mode()



var rate=1.0
func _physics_process(delta):
	sc.set_base_stat("Ball.ball_scale",follow_size)
	follow_size=lerpf(follow_size,target_size,delta*rate)
	
	
		

func vacc(_ball_attacker:BallBodyBase,_ball:BallBodyBase):
	if _ball_attacker.team!=ball.team:
		return
	if !enabled:
		return
	var dir = ball.global_position.direction_to(_ball.global_position)
	ball.set_velocity(max(700,ball.get_velocity().length())*dir)
	particles.emitting=true
	sc.set_base_stat("Ball.velocity",triggered_velocity)
	sc.set_base_stat("Hitbox.tick_wait",0.035)
	sc.set_base_stat("HitboxDamager.hitstop_scale",0.04)
	sc.set_base_stat("HitboxDamager.knockback",0)
	$"../Scaler/Hitbox/HitboxDamager".knockback_logic="VELOCITY_BASED"
	ball.mass=1
	target_size=1.35
	rate=0.5
	
	
@onready var particles = $"../Visuals/CPUParticles2D"

func switch_mode():
	sc.set_base_stat("Hitbox.active",true)
	ball.mass=3
	enabled=true
	sc.set_base_stat("Ball.velocity",slow_velocity)
	ball.set_collision_layer_value(3,false)
	ball.set_collision_layer_value(7,false)
	ball.set_wall_collide(false)
	$"../Scaler/Hitbox/HitboxDamager".knockback_logic="DIRECTION_BASED"
	target_size=2.5
	
