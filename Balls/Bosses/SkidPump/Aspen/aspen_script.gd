extends BehaviourScript
var fake:bool=true:
	set(val):
		fake=val
		sc.set_base_stat("HitProcessor.hitstop_scale",0.1 if fake else 1)
		sc.set_base_stat("HitProcessor.damage_scale",0.1 if fake else 1)
		
const CARD_PROJ = preload("uid://8egi7nkwq1rr")
const PIE_PROJ = preload("uid://b7ly10d62yko3")

func card_attack():
	if !fake:return
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
		
		
	for i in 4:
		var copydir=dir
		
		var proj = spawn_thing(CARD_PROJ)
		copydir =deg_to_rad( rad_to_deg(dir.angle()) +15*i - 30)
	
		copydir = Vector2.RIGHT.rotated(copydir)
		proj.set_velocity(copydir*1500)

func pie_attack():
	if !fake:return
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
		
		
	var proj = spawn_thing(PIE_PROJ)
	
	proj.set_velocity(dir*1200)

func _ready():
	super()
	%PianoLooper.trigger.connect(piano_attack)
	%CardLooper.trigger.connect(card_attack)
	%PieLooper.trigger.connect(pie_attack)
	%HealthManager.zero_health.connect(petrify)
	%ShootLooper.trigger.connect(mushspawn)
	
	for i in get_tree().get_nodes_in_group("Main"):
		if i.team ==1:
			StatusEffectManager.set_effect(ball,i,"MUSHROOM",10)
	unexpose()
	
	StatusEffectManager.effect_update.connect(check_shroom)
	await get_tree().process_frame
	
	fake = fake

const PIANO = preload("uid://bt4esedj6ik2s")

func piano_attack():
	
	if !fake:return
	var target=Global.closest_ball(ball)
	if target==null:
		target=Global.get_random_position_in_arena(ball.global_position)
	else:
		target=target.global_position
	spawn_thing(PIANO).global_position=target
	

func petrify():
	SoundQueue.play("res://Balls/Bosses/SkidPump/Aspen/solidify.wav",1,1.5)
	SoundQueue.play("res://Balls/Bosses/SkidPump/Aspen/spooky.wav",1,1.5)
	EventManager.special_move(ball,null,"")
	StatusEffectManager.effect_update.disconnect(check_shroom)
	fake=false
	sc.set_base_stat("HitProcessor.immune",true)
	dead=true
	%ShootLooper.active=false
	sc.set_base_stat("Ball.velocity",0)
	sc.set_base_stat("Ball.normalizer_speed_down",15)
	sc.set_base_stat("Ball.mass",999)
	await delay(3)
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

func check_shroom():
	if dead:return
	var shroom_count = 0
	for i in StatusEffectManager.get_balls_with_status("MUSHROOM"):
		var eff=StatusEffectManager.effected[i].get("MUSHROOM",null)
		if eff!=null:
			shroom_count+=eff.counter
			
	if fake and shroom_count <= 0:
		expose()
	elif expose_time>5 and !fake and shroom_count>=10:
		unexpose()
var expose_time:float=0

func expose():
	if dead:return
	fake = false
	
	sc.set_base_stat("Ball.velocity",150)
	await delay(2.4)
	sc.set_base_stat("ContactDamager.enabled",true)
	sc.set_base_stat("Ball.velocity",650 if fake else 1200)
	SoundQueue.play("res://Balls/Bosses/SkidPump/Aspen/spooky.wav",1,1.5)
	expose_time=0
	EventManager.special_move(ball,null,"")
	%ShootLooper.active = !fake

func unexpose():
	if dead:return
	fake = true
	SoundQueue.play("res://Balls/Bosses/SkidPump/Aspen/metal-wind-chimes-magic-spell_107bpm_F_minor.wav")
	sc.set_base_stat("ContactDamager.enabled",false)
	sc.set_base_stat("Ball.velocity",650 if fake else 1200)
	%ShootLooper.active = !fake
	
func hit_process(data:Dictionary):
	if data.ID!="ContactHit":return
	if data.ATTACKER.team!=ball.team:return
	if data.ATTACKER == ball:
		StatusEffectManager.set_effect(ball.creator_ball,data.VICTIM,"MUSHROOM",3)
	
	
