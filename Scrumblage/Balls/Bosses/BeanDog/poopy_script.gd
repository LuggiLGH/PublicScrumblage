extends BehaviourScript

var attached:BallBodyBase
@export var superpoop:bool=false
func _ready():
	super()
	$"../hitbox".hit_ball.connect(trap)
	$"../GPUParticles2D".emitting=false
	if superpoop:
		stacks+=2
	
var delaay_tick = 0.2

var stacks = 8
var scale=1.0
func trap(victim):
	if victim.team==ball.team:
		return
	if victim.is_in_group("AntiInteract") or !victim.is_in_group("Main"):
		return
	SoundQueue.play("res://Sounds/squash.wav",1,0.4)
	stacks-=1
	scale-=0.05
	sc.set_base_stat("Ball.ball_scale",scale)
	StatusEffectManager.set_effect(victim,"STINKY",1)
	if superpoop:
		StatusEffectManager.set_effect(victim,"STINKY",2)
		
	if stacks==0:
		ball.queue_free()
	

var planted=false

func _physics_process(delta: float) -> void:
		
	if attached!=null:
		ball.global_position = attached.global_position
		return
	
	if planted:
		return
	if ball.get_velocity().length()<=10:
		planted=true
		ball.set_collision_layer_value(3,false)
		
		await delay(1)
		$"../GPUParticles2D".emitting=true
		await delay(0.15)
		sc.set_base_stat("Hitbox.active",true)
		
	
	
	
	
	return
