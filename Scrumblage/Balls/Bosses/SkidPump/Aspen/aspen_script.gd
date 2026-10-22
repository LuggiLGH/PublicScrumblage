extends BehaviourScript
var fake:bool=true:
	set(val):
		fake=val
		sc.set_base_stat("HitProcessor.immune",true if fake else false)
		sc.set_base_stat("HitProcessor.damage_scale",0.1 if fake else 1.5)

func _ready():
	super()
	%HealthManager.zero_health.connect(petrify)
	fake = fake
	%ShootLooper.trigger.connect(mushspawn)
	
	for i in get_tree().get_nodes_in_group("Main"):
		if i.team != ball.team:
			StatusEffectManager.set_effect(ball,i,"MUSHROOM",10)
	unexpose()
	
	StatusEffectManager.effect_update.connect(check_shroom)

func petrify():
	EventManager.special_move(ball,null,"")
	StatusEffectManager.effect_update.disconnect(check_shroom)
	fake=false
	sc.set_base_stat("HitProcessor.immune",true)
	dead=true
	%ShootLooper.active=false
	sc.set_base_stat("Ball.velocity",0)
	sc.set_base_stat("Ball.normalizer_speed_down",10)
	sc.set_base_stat("Ball.mass",999)
	await delay(4)
	ball.queue_free()
	
var dead=false
func _process(delta: float) -> void:
	%Default3.modulate.a = lerpf(%Default3.modulate.a,0 if fake else 1,delta)
	%Default2.modulate.a = lerpf(%Default2.modulate.a,0 if fake else 1,delta)
	$"../Maxresdefault".modulate.a = lerpf($"../Maxresdefault".modulate.a,1 if fake else 0.0,delta)
	
const MUSHROOM = preload("uid://2oepq22ctyhc")

func mushspawn():
	var m = spawn_thing(MUSHROOM)
	m.set_velocity(Vector2(1,1))
	m.global_position += Global.get_random_direction() * randf_range(0,100)

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:return
	if fake==false:
		expose_time+=delta
	if dead: $"../Visuals".shake_start()

func check_shroom():
	if fake and StatusEffectManager.get_balls_with_status("MUSHROOM").size() <= 1:
		expose()
	elif expose_time>5 and !fake and StatusEffectManager.get_balls_with_status("MUSHROOM").size() > 1:
		unexpose()
var expose_time:float=0

func expose():
	fake = false
	await delay(2)
	
	sc.set_base_stat("Ball.velocity",650 if fake else 1200)
	expose_time=0
	EventManager.special_move(ball,null,"")
	%ShootLooper.active = !fake

func unexpose():
	fake = true
	
	sc.set_base_stat("Ball.velocity",650 if fake else 1200)
	%ShootLooper.active = !fake
