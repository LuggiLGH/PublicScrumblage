extends BehaviourScript
var max_scale=2.5
var slow_velocity=100
var triggered_velocity=1250
var enabled=false
var bounce_amount=5
var target_size:float=1.0
var follow_size:float=1.0
var can_seek:float=0
func _ready():
	super()
	switch_mode()
	#ball.bounce_wall.connect(bounce.unbind(1))
	
#
#func bounce():
	#bounce_amount-=1
	#if bounce_amount<=0 and enabled==false:
		#switch_mode()



var rate=1.0
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	can_seek+=delta
	sc.set_base_stat("Ball.ball_scale",follow_size)
	follow_size=lerpf(follow_size,target_size,delta*rate)
	
	if %Seek.enabled:
		%Seek.rotation_strength = seek_strength
		seek_strength = lerpf(seek_strength,0.0,delta*1.85)
		var sval = pow(clampf(ball.get_velocity().length()/triggered_velocity,0.0,1.0),1.15)
		sc.set_base_stat("Hitbox.tick_wait",lerpf(0.125,0.04,sval))
		%RotNode.rotation_rate=240 + 500+sval
		
var seek_strength:float=0.0
func vacc(_ball_attacker:BallBodyBase,_ball:BallBodyBase):
	if can_seek<0.5:
		return
	if _ball_attacker.team!=ball.team:
		return
	if !enabled:
		return
	SoundQueue.play("res://Balls/Fighters/MAI/short-robotic-notification-sound-sfx.wav")
	
	$AI.active=true
	%Seek.enabled=true
	%Seek.target = _ball
	seek_strength=9
	var dir = ball.global_position.direction_to(_ball.global_position)
	ball.set_velocity(clampf(ball.get_velocity().length(),650,850)*dir)
	particles.emitting=true
	sc.set_base_stat("Ball.velocity",triggered_velocity)
	sc.set_base_stat("HitboxDamager.hitstop_scale",0.04)
	sc.set_base_stat("HitboxDamager.knockback",0)
	$"../Scaler/Hitbox/HitboxDamager".knockback_logic="VELOCITY_BASED"
	ball.mass=1
	target_size=1.2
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
	
