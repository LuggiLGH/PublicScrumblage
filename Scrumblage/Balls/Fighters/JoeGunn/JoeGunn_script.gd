extends BehaviourScript

func _ready():
	super()
	%Gun.visible=false
	%Smg.visible=false
	%Baton.visible=false
	%Gun2.visible=false
	%Smg2.visible=false
	%Baton2.visible=false
	
var weapon_tags=[
	"Baton","Knuckle","Gun","Smg"
]
var weapon1_state="Attenae":
	set(val):
		weapon1_state=val
		%Attennae.visible=weapon1_state=="Attenae"
		sc.set_base_stat("Attenae1Hitbox.active",weapon1_state=="Attenae")
		
		%Gun.visible = weapon1_state=="Gun"
		
		%Smg.visible = weapon1_state=="Smg"
		
		%Rotater.flipper_min = 1 if weapon1_state!="Baton" else 9
		%Baton.visible = weapon1_state=="Baton"
		sc.set_base_stat("Baton1Hitbox.active",weapon1_state=="Baton")
		
		%Knuckle.visible = weapon1_state=="Knuckle"
		sc.set_base_stat("Knuckle1Hitbox.active",weapon1_state=="Knuckle")
		sc.set_base_stat("Rotater.bounce_spin_boost",9 if weapon1_state=="Knuckle" else 2)
		sc.set_base_stat("Rotater.normalizer_rate",6 if weapon1_state=="Knuckle" else 9)
		
var weapon2_state="Attenae":
	set(val):
		weapon2_state=val
		%Attennae2.visible=weapon2_state=="Attenae"
		sc.set_base_stat("Attenae2Hitbox.active",weapon2_state=="Attenae")
		
		%Gun2.visible = weapon2_state=="Gun"
		%Smg2.visible = weapon2_state=="Smg"
		
		%Rotater2.flipper_min = 1 if weapon2_state!="Baton" else 9
		%Baton2.visible = weapon2_state=="Baton"
		sc.set_base_stat("Baton2Hitbox.active",weapon2_state=="Baton")
		
		%Knuckle2.visible = weapon2_state=="Knuckle"
		sc.set_base_stat("Knuckle2Hitbox.active",weapon2_state=="Knuckle")
		sc.set_base_stat("Rotater2.bounce_spin_boost",9 if weapon2_state=="Knuckle" else 2)
		sc.set_base_stat("Rotater2.normalizer_rate",6 if weapon2_state=="Knuckle" else 9)
var w1_upkeep:float=0
var w2_upkeep:float=0

var duration:float=6
func hit_process(data:Dictionary):
	if data["ATTACKER"]==ball:
		if data["ID"]=="ATT1":
			%HealthManager.add_overhealth(4)
			weapon1_state = weapon_tags.pick_random()
			w1_upkeep = duration
		if data["ID"]=="ATT2":
			%HealthManager.add_overhealth(4)
			weapon2_state = weapon_tags.pick_random()
			w2_upkeep = duration

var frenzystacks=0:
	set(val):
		if frenzystacks!=val:
			frenzystacks=val
			var bounce_amount = 350
			
			if frenzystacks==1:
				bounce_amount+=100
			if frenzystacks==2:
				bounce_amount+=225
				
			sc.set_base_stat("Ball.velocity",bounce_amount)
			
			sc.set_base_stat("Rotater.rotation_rate",2+pow(frenzystacks,2))
			sc.set_base_stat("Rotater2.rotation_rate",3.2+pow(frenzystacks,2))

var gun1_time:float=0.0
var gun2_time:float=0.0
var gun_cd:float=1.2
var gun_bullet_speed:float=1400
var gun_delay = 0.2

var smg1_time:float=0.0
var smg2_time:float=0.0
var smg_cd:float=2.2
var smg_bullet_speed:float=1800
var spray_delay = 0.04
var spray_count=8

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	var calc_f=0
	if w1_upkeep>0:
		calc_f+=1
		w1_upkeep = max(0.0,w1_upkeep-delta)
		if w1_upkeep<=0:
			weapon1_state="Attenae"
	
	if w2_upkeep>0:
		calc_f+=1
		w2_upkeep = max(0.0,w2_upkeep-delta)
		if w2_upkeep<=0:
			weapon2_state="Attenae"
	frenzystacks=calc_f
	
	if weapon1_state=="Gun":
		gun1_time+=delta+delta*(frenzystacks-1)/2.0
		if gun1_time>gun_cd:
			gun1_time=0
			shoot1()
	
	if weapon2_state=="Gun":
		gun2_time+=delta+delta*(frenzystacks-1)/2.0
		if gun2_time>gun_cd:
			gun2_time=0
			shoot2()
	
	if weapon1_state=="Smg":
		smg1_time+=delta+delta*(frenzystacks-1)/2.0
		if smg1_time>smg_cd:
			smg1_time=0
			spray1()
	
	if weapon2_state=="Smg":
		smg2_time+=delta+delta*(frenzystacks-1)/2.0
		if smg2_time>smg_cd:
			smg2_time=0
			spray2()
			
const JOE_GUNN_BULLET = preload("uid://cyp4pnoxjsrc")
const JOE_GUNN_MINI_BULLET = preload("uid://cvyf3ff2xoh6e")
	
func shoot1():
	await %Rotater.rotate_to(Global.dir_closest_ball(ball,%Rotater.rotation).angle(),gun_delay)
	SoundQueue.play("res://Sounds/layered-gunshot-7_A_minor.wav",1,0.7)
	var newbullet=spawn_thing(JOE_GUNN_BULLET)
	newbullet.global_position = %Gun1Spawn.global_position
	newbullet.set_velocity(gun_bullet_speed*%Rotater.vec_dir())
	
func shoot2():
	await %Rotater2.rotate_to(Global.dir_closest_ball(ball,%Rotater2.rotation).angle(),gun_delay)
	SoundQueue.play("res://Sounds/layered-gunshot-7_A_minor.wav",1,0.7)
	var newbullet=spawn_thing(JOE_GUNN_BULLET)
	newbullet.global_position = %Gun2Spawn.global_position
	newbullet.set_velocity(gun_bullet_speed*%Rotater2.vec_dir())


	
func spray1():
	for i in range(spray_count):
		await delay(spray_delay)
		SoundQueue.play("res://Sounds/layered-gunshot-7_A_minor.wav",1.4,0.4)
		var newbullet=spawn_thing(JOE_GUNN_MINI_BULLET)
		newbullet.global_position = %Smg1Spawn.global_position
		newbullet.set_velocity(smg_bullet_speed*(%Rotater.vec_dir()*4+Global.get_random_direction()).normalized())
	
func spray2():
	for i in range(spray_count):
		await delay(spray_delay)
		SoundQueue.play("res://Sounds/layered-gunshot-7_A_minor.wav",1.4,0.4)
		var newbullet=spawn_thing(JOE_GUNN_MINI_BULLET)
		newbullet.global_position = %Smg2Spawn.global_position
		newbullet.set_velocity(smg_bullet_speed*(%Rotater2.vec_dir()*4+Global.get_random_direction()).normalized())
