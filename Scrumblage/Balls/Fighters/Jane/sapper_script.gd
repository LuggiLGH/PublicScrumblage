extends BehaviourScript

func _ready():
	super()
	$"../Sapbox".hit_ball.connect(trap)
	
var delaay_tick = 0.2
func trap(victim):
	if victim.team==ball.team:
		return
	
	if victim.is_in_group("AntiInteract"):
		return
	
	ball.visible=false
	sc.set_base_stat("Hitbox.active",false)
	sc.set_base_stat("Ball.collision_disabled",true)
	
	await delay(delaay_tick)
	StatusEffectManager.set_effect(victim,"ELECTRO",1)
	await delay(delaay_tick)
	StatusEffectManager.set_effect(victim,"ELECTRO",1)
	await delay(delaay_tick)
	StatusEffectManager.set_effect(victim,"ELECTRO",1)
	await delay(delaay_tick)
	StatusEffectManager.set_effect(victim,"ELECTRO",1)
	
	queue_free()

var planted=false
func _physics_process(delta: float) -> void:
	if planted:
		return
	if ball.get_velocity().length()<=10:
		planted=true
		ball.set_collision_layer_value(3,false)
		
		await delay(1)
		sc.set_base_stat("Hitbox.active",true)
		await delay(0.15)
		$"../GPUParticles2D".emitting=true
		
	
	
	
	
	return
