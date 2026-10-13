extends BehaviourScript
@onready var rotater = $"../Rotater"

var counter=0.0
var shot_count=20
var current_shoots = 0
var bullet_res = load("res://Balls/Fighters/MGG/MggBullet.tscn")
@onready var cd = $"../StatsUI/BallStatDisplay/Box/BattleBar/CD"
@onready var hit_processor = $"../HitProcessor"

var rot_lock=null
@onready var meter_manager = $"../MeterManager"
var rot_spin
var base_rotation
func _ready():
	super()
	#lazer_area.visible=false
	sc=ball.stat_controller
	#$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/ClashBouncer".clash.connect(clash_inc)
	#EventManager.status_effected.connect(status_lazer)
	
	rot_spin=rotater.bounce_spin_boost
	base_rotation = rotater.rotation_rate
	
	hit_processor.damaged.connect(slow_down.unbind(1))
	overclock_end()
	
func slow_down(dmg):
	
	if !heat_active:
		speed_stacks -= dmg * 0.65
		speed_stacks = max(0,speed_stacks)

	
func hit_process(data):
	var attacker = data.get("ATTACKER",null)
	var victim = data.get("VICTIM",null)
	if burning_bullet_list.has(attacker):
		StatusEffectManager.set_effect(ball,victim,"BURNING",0.5,{"SOURCE":ball})
	#if attacker == ball and meter_manager.meter>50.0:
		#StatusEffectManager.set_effect(victim,"BURNING",1,{"SOURCE":ball})
		

	

var heat_active=false
@onready var overclock_sprite = $"../Visuals/Overclock"

@onready var overheat_miku_sfx = $"../OverheatMikuGG"

func overclock():
	if ball.skin == "Halloween":
		EventManager.special_move(ball,null,"res://Balls/Fighters/MGG/Halloween/OverheatMikuGG.wav")
	else: 
		EventManager.special_move(ball,null,"res://Balls/Fighters/MGG/OverheatMGG.wav")
	heat_active=true
	if ball.skin == "Halloween":
		weapon_flipper.modulate = Color(1.102, 1.977, 2.173, 1.0)
	else:
		weapon_flipper.modulate=Color("fc835b")
	current_shoots=0.0
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2".visible=true
	sc.set_base_stat("Hitbox.active",false)
	sc.set_base_stat("Hitbox2.active",false)
	sc.set_base_stat("ClashBouncer.ignorable",true)
	#sc.set_base_stat("ClashBouncer.ignore_clash",true)
	overclock_sprite.visible=true

func overclock_end():
	heat_active=false
	speed_stacks=0
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2".visible=false
	sc.set_base_stat("Hitbox.active",true)
	sc.set_base_stat("Hitbox2.active",false)
	sc.set_base_stat("ClashBouncer.ignorable",false)
	#sc.set_base_stat("ClashBouncer.ignore_clash",false)
	overclock_sprite.visible=false

var cooldown = 0.2
var speed_stacks=0
var fastest_rate=0.08
var fastestest_rate=0.04
var accel_rate = 1

func scale_val():
	return min(1.0,pow(speed_stacks/bullet_needed,0.65))
@onready var gpu_particles_2d: GPUParticles2D = $"../GPUParticles2D"

var bullet_needed=10
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	if meter_manager.scale_value()<0.5:
		gpu_particles_2d.amount_ratio= 0.0
	else:
		gpu_particles_2d.amount_ratio=meter_manager.scale_value()/2.0
	speed_stacks+=accel_rate*delta
	speed_stacks=min(bullet_needed,speed_stacks)
	if !heat_active:
		
		#meter_manager.gain_meter(delta*(- 2 + (1 * (5* (1.0-pow(health_manager.health_scale(),2))))))
		counter+=delta
		if counter>lerp(cooldown,fastest_rate,scale_val()):
			shoot_bullet()
			counter=0.0
			sc.set_base_stat("Ball.velocity",620.0-550.0*scale_val())
			sc.set_base_stat("Rotater.bounce_spin_boost", max(0.1,rot_spin*(1.0-scale_val())))
			sc.set_base_stat("Rotater.rotation_rate", max(0.05,base_rotation*(1.0-scale_val())))
		meter_manager.lose_meter(1.5*delta)
		if ball.skin == "Halloween" and ball.creator_ball.is_in_group("Main"):
			weapon_flipper.modulate=Color(1.0, 1.0, 1.0, 1.0).lerp(Color(1.102, 1.977, 2.173, 1.0),0.75*(meter_manager.meter/meter_manager.max_meter))
		else:
			weapon_flipper.modulate=Color(1.0, 1.0, 1.0, 1.0).lerp(Color("fc835b"),0.75*(meter_manager.meter/meter_manager.max_meter))
	
		sc.set_base_stat("HitProcessor.damage_scale",1)
	else:
		sc.set_base_stat("HitProcessor.damage_scale",1.5)
		meter_manager.lose_meter(20*delta)
		counter+=delta
		if counter>fastestest_rate:
			shoot_bullet(true)
			counter=0.0
			ball.stat_controller.set_base_stat("Rotater.bounce_spin_boost", max(0.1,rot_spin*(1.0-min(1,speed_stacks/bullet_needed))))
		if meter_manager.meter<=0.0:
			overclock_end()
		
	if cd:
		cd.value=100*min(1,(speed_stacks/bullet_needed))

	
	

@onready var weapon = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon"
@onready var weapon_flipper = $"../Rotater/WeaponHolder/WeaponFlipper"

func set_shot_count(val):
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Node2D/Count".text=str(shot_count)
	
	
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var weapon_hitbox_2 = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2"

@onready var health_manager: HealthManager = $"../HealthManager"

func gunshot_sound():
	match ball.skin:
		"Halloween":
			SoundQueue.play("res://Balls/Fighters/MGG/Halloween/Pew_Kumi.wav",0.8+scale_val()*0.7+0.2*randf(),0.3)
		_:
			SoundQueue.play("res://Balls/Fighters/MGG/MachineGunShot.wav",0.6+scale_val()*0.7+0.2*randf(),0.5)

func shoot_bullet(burning=false):
	
	if !heat_active:
		meter_manager.gain_meter(1)
		if meter_manager.is_full():
			overclock()
	
	gunshot_sound()

	var dir =Vector2.RIGHT.rotated(weapon_hitbox.global_rotation)
	var newb = spawn_thing(bullet_res)
	var start_velo = 2000
	if burning:
		start_velo=5000
		newb.get_node("Smoke").emitting=true
		if ball.skin == "Halloween":
			weapon_flipper.modulate = Color(1.102, 1.977, 2.173, 1.0)
		else:
			weapon_flipper.modulate = Color("fc835b")
		burning_bullet_list.append(newb)
		newb.tree_exiting.connect(delete_bullet.bind(newb))
		newb.get_node("Visuals").get_node("Default").get_node("Burning").visible=true
		
		#newb.stat_controller.set_base_stat("HitboxDamager.damage",0)
	newb.set_velocity(dir*start_velo)
	ball.add_velocity(-dir * 80)
	if abs(rotater.angular_velocity)<=2.5:
		rotater.add_a_velocity(0.7)
		
	var pos = marker_2d.global_position
	if ray_cast_2d.is_colliding():
		pos = ray_cast_2d.get_collision_point()
		var normal = ray_cast_2d.get_collision_normal()
		pos += normal * 30.0
	newb.global_position=pos
	
	if burning:
		
		gunshot_sound()
		await delay(0.1)
		var newb2 = spawn_thing(bullet_res)
		
		newb2.get_node("Smoke").emitting=true
		var dir2=Vector2.RIGHT.rotated(weapon_hitbox_2.global_rotation)
		if ball.skin == "Halloween":
			weapon_flipper.modulate = Color(1.102, 1.977, 2.173, 1.0)
		else:
			weapon_flipper.modulate = Color("fc835b")
		burning_bullet_list.append(newb2)
		newb2.tree_exiting.connect(delete_bullet.bind(newb2))
		
		newb2.set_velocity(dir2*start_velo)
		ball.add_velocity(-dir2 * 80)
		newb2.get_node("Visuals").get_node("Default").get_node("Burning").visible=true
		if abs(rotater.angular_velocity)<=5:
			rotater.add_a_velocity(0.5)
			
		var pos2 = marker_2d_2.global_position
		if ray_cast_2d_2.is_colliding():
			pos2 = ray_cast_2d_2.get_collision_point()
			var normal = ray_cast_2d_2.get_collision_normal()
			pos2 += normal * 30.0
		newb2.global_position=pos2
		
		#newb2.stat_controller.set_base_stat("HitboxDamager.damage",0)
		
@onready var marker_2d_2 = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2/Marker2D"
@onready var ray_cast_2d_2 = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2/RayCast2D"

		
		
		
	
	#var script=newb.get_node("BulletScript")
	#script.connected.connect(bullet_connect.bind(newb))
@onready var ray_cast_2d = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/RayCast2D"
@onready var marker_2d = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/Marker2D"
var burning_bullet_list=[]

func delete_bullet(bullet):
	burning_bullet_list.erase(bullet)
