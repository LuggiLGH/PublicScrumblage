extends BehaviourScript
@onready var rotater = $"../Rotater"

var counter=0.0
var shot_count=20
var current_shoots = 0
var bullet_res = load("res://Balls/Fighters/MGG/MggBullet.tscn")
@onready var cd = $"../StatsUI/BallStatDisplay/BattleBar/CD"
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
		speed_stacks -= dmg * 1.35
		speed_stacks = max(0,speed_stacks)

	
func hit_process(data):
	var attacker = data.get("ATTACKER",null)
	var victim = data.get("VICTIM",null)
	var id = data.get("ID",null)
	var crit = data.get("CRIT",false)
	var type = data.get("TYPE")
	if burning_bullet_list.has(attacker):
		StatusEffectManager.set_effect(victim,"BURNING",1,{"SOURCE":ball})
	if attacker == ball and meter_manager.meter>50.0:
		StatusEffectManager.set_effect(victim,"BURNING",1,{"SOURCE":ball})
		

var min_delay = 0.075
	

var heat_active=false
@onready var overclock_sprite = $"../Visuals/Overclock"

func overclock():
	
	heat_active=true
	weapon_flipper.modulate=Color("fc835b")
	current_shoots=0.0
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2".visible=true
	sc.set_base_stat("Hitbox2.active",true)
	sc.set_base_stat("ClashBouncer",false)
	overclock_sprite.visible=true

func overclock_end():
	heat_active=false
	speed_stacks=0
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2".visible=false
	sc.set_base_stat("Hitbox2.active",false)
	sc.set_base_stat("ClashBouncer",true)
	overclock_sprite.visible=false

var cooldown = 0.9
var speed_stacks=0
var fastest_rate=0.2
#var overclock_rate=0.08
var accel_rate = 1

var bullet_needed=12.0
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
		
	speed_stacks+=accel_rate*delta
	speed_stacks=min(bullet_needed,speed_stacks)
	if !heat_active:
		counter+=delta
		if counter>lerp(cooldown,fastest_rate,min(1.0,pow(speed_stacks/bullet_needed,0.8))):
			shoot_bullet()
			counter=0.0
			ball.stat_controller.set_base_stat("Rotater.bounce_spin_boost", max(0.1,rot_spin*(1.0-pow(min(1,speed_stacks/bullet_needed),0.8))))
			ball.stat_controller.set_base_stat("Rotater.rotation_rate", max(0.05,base_rotation*(1.0-pow(min(1,speed_stacks/bullet_needed),0.8))))
		meter_manager.lose_meter(3*delta)
		weapon_flipper.modulate=Color(1.0, 1.0, 1.0, 1.0).lerp(Color("fc835b"),0.75*(meter_manager.meter/meter_manager.max_meter))
	
	else:
		meter_manager.lose_meter(20*delta)
		counter+=delta
		if counter>fastest_rate:
			shoot_bullet(true)
			counter=0.0
			ball.stat_controller.set_base_stat("Rotater.bounce_spin_boost", max(0.1,rot_spin*(1.0-min(1,speed_stacks/bullet_needed))))
		if meter_manager.meter<=0.0:
			overclock_end()
		
	cd.value=100*min(1,(speed_stacks/bullet_needed))

	
	

@onready var weapon = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon"
@onready var weapon_flipper = $"../Rotater/WeaponHolder/WeaponFlipper"

func set_shot_count(val):
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Node2D/Count".text=str(shot_count)
	
func scale_val():
	return pow((min(float(shot_count),20)/20.0),2)
	
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var weapon_hitbox_2 = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2"

@onready var health_manager: HealthManager = $"../HealthManager"

func shoot_bullet(burning=false):
	
	if !heat_active:
		meter_manager.gain_meter(3 + 6*min(1.0,(100.0-health_manager.health)/100.0))
		if meter_manager.is_full():
			overclock()
	
	SoundQueue.play("res://Sounds/layered-gunshot-7_A_minor.wav",1.2,0.5)

	var dir =Vector2.RIGHT.rotated(weapon_hitbox.global_rotation)
	var newb = spawn_thing(bullet_res)
	var start_velo = 1750
	if burning:
		weapon_flipper.modulate = Color("fc835b")
		burning_bullet_list.append(newb)
		newb.tree_exiting.connect(delete_bullet.bind(newb))
		start_velo=2500
		newb.get_node("BulletScript").bounce_count=2
		newb.velocity=2200
		newb.get_node("Visuals").get_node("Burning").visible=true
	newb.set_velocity(dir*start_velo)
	ball.add_velocity(-dir * 200)
	if abs(rotater.angular_velocity)<=3:
		rotater.add_a_velocity(1)
		
	var pos = marker_2d.global_position
	if ray_cast_2d.is_colliding():
		pos = ray_cast_2d.get_collision_point()
		var normal = ray_cast_2d.get_collision_normal()
		pos += normal * 50.0
	newb.global_position=pos
	
	
	if burning:
		
		SoundQueue.play("res://Sounds/layered-gunshot-7_A_minor.wav",1.18,0.4)
		await delay(0.1)
		var newb2 = spawn_thing(bullet_res)
		
		var dir2=Vector2.RIGHT.rotated(weapon_hitbox_2.global_rotation)
		weapon_flipper.modulate = Color("fc835b")
		burning_bullet_list.append(newb2)
		newb2.tree_exiting.connect(delete_bullet.bind(newb2))
		start_velo=2500
		newb2.get_node("BulletScript").bounce_count=2
		newb2.velocity=2200
		newb2.set_velocity(dir2*start_velo)
		ball.add_velocity(-dir2 * 200)
		newb2.get_node("Visuals").get_node("Burning").visible=true
		if abs(rotater.angular_velocity)<=5:
			rotater.add_a_velocity(1)
			
		var pos2 = marker_2d_2.global_position
		if ray_cast_2d_2.is_colliding():
			pos2 = ray_cast_2d_2.get_collision_point()
			var normal = ray_cast_2d_2.get_collision_normal()
			pos2 += normal * 50.0
		newb2.global_position=pos2
		
@onready var marker_2d_2 = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2/Marker2D"
@onready var ray_cast_2d_2 = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2/RayCast2D"

		
		
		
	
	#var script=newb.get_node("BulletScript")
	#script.connected.connect(bullet_connect.bind(newb))
@onready var ray_cast_2d = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/RayCast2D"
@onready var marker_2d = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/Marker2D"
var burning_bullet_list=[]

func delete_bullet(bullet):
	burning_bullet_list.erase(bullet)
