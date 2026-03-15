extends BehaviourScript
var max_scale=2.5
var slow_velocity=300
var enabled=false
var bounce_amount=5

func _ready():
	super()
	
	ball.bounce_wall.connect(bounce.unbind(1))
	

func bounce():
	bounce_amount-=1
	if bounce_amount<=0 and enabled==false:
		switch_mode()

var max_hitstop=0.12

var hitstop_value=max_hitstop
@onready var damage_area = $"../FireHitbox/DOT"


func _physics_process(delta):
	hitstop_value=min(hitstop_value+0.04*delta,max_hitstop)
	
func damage_tick():
	var hit=false
	if enabled:
		var bodies = damage_area.get_overlapping_bodies()
		for i in bodies:
			if !i is BallBodyBase:
				continue
			if i.team != ball.team:
				var dir = (ball.global_position.direction_to(i.global_position)).normalized()
				var data_dict={"DAMAGE":3,
				"ATTACKER":ball,
				"VICTIM":i,
				"DIRECTION":dir,
				"SELF_KNOCKBACK":0.0,
				"KNOCKBACK":1.0,
				"CRIT_CHANCE":0.0,
				"CRIT_MULTIPLIER":2,
				"TYPE":"Projectile",
				"HITSTOP_OVERRIDE":hitstop_value}
					
				EventManager.hit.emit(data_dict)
				hit=true
	if hit:
		print(hitstop_value)
		hitstop_value=hitstop_value*0.5
		

func vacc(_ball_attacker:BallBodyBase,_ball:BallBodyBase):
	if _ball_attacker.team!=ball.team:
		return
	var dir = ball.global_position.direction_to(_ball.global_position)
	ball.set_velocity(max(700,ball.get_velocity().length())*dir)
	particles.emitting=true
	
@onready var particles = $"../FireHitbox/TeamColor/CPUParticles2D"

func switch_mode():
	
	$SawLoop.trigger.connect(damage_tick)
	ball.mass=3
	enabled=true
	sc.set_base_stat("Ball.velocity",slow_velocity)
	ball.set_collision_layer_value(3,false)
	ball.set_collision_layer_value(7,false)
	ball.set_collision_mask_value(1,false)
	
	var tween=create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_QUAD)
	tween.tween_property($"../FireHitbox","scale",Vector2(max_scale,max_scale),0.7)
	tween.tween_property($"../CollisionShape2D","scale",Vector2(max_scale,max_scale),0.7)
