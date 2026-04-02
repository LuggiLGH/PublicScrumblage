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
	
func slow_down(dmg):
	
	if !heat_active:
		speed_stacks -= dmg * 1.5
		speed_stacks = max(0,speed_stacks)

	
func hit_process(data):
	var attacker = data.get("ATTACKER",null)
	var victim = data.get("VICTIM",null)
	var id = data.get("ID",null)
	var crit = data.get("CRIT",false)
	var type = data.get("TYPE")
	if burning_bullet_list.has(attacker):
		StatusEffectManager.set_effect(victim,"BURNING",2)
	if attacker == ball and meter_manager.meter>50.0:
		StatusEffectManager.set_effect(victim,"BURNING",1)
		

var min_delay = 0.075
	

var heat_active=false

func overclock():
	heat_active=true
	weapon.modulate=Color("fc835b")
	current_shoots=0.0

func overclock_end():
	heat_active=false
	speed_stacks=0

var cooldown = 0.9
var speed_stacks=0
var fastest_rate=0.2
var overclock_rate=0.08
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
		weapon.modulate=Color(1.0, 1.0, 1.0, 1.0).lerp(Color("fc835b"),0.75*(meter_manager.meter/meter_manager.max_meter))
	
	else:
		meter_manager.lose_meter(20*delta)
		counter+=delta
		if counter>overclock_rate:
			shoot_bullet(true)
			counter=0.0
			ball.stat_controller.set_base_stat("Rotater.bounce_spin_boost", max(0.1,rot_spin*(1.0-min(1,speed_stacks/bullet_needed))))
		if meter_manager.meter<=0.0:
			overclock_end()
		
		#meter_manager.lose_meter(1*delta)
	
	cd.value=100*min(1,(speed_stacks/bullet_needed))

	
	

@onready var weapon = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon"

func set_shot_count(val):
	
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Node2D/Count".text=str(shot_count)
	
func scale_val():
	return pow((min(float(shot_count),20)/20.0),2)

func shoot_bullet(burning=false):
	if !heat_active:
		meter_manager.gain_meter(3)
		
		if meter_manager.is_full():
			overclock()
	SoundQueue.play("res://Sounds/layered-gunshot-7_A_minor.wav",1.2,0.4)
	set_shot_count(shot_count-1)
	var dir =Vector2.RIGHT.rotated(rotater.rotation)
	var newb = bullet_res.instantiate()
	ball.get_parent().add_child(newb)
	newb.hitstop_effect(ball.freezed)
	newb.set_team(ball.team)
	var start_velo = 1450
	if burning:
		dir=Vector2.RIGHT.rotated(deg_to_rad(rotater.rotation_degrees+(15-(randf()*30))))
		newb.modulate = Color("fc835b")
		burning_bullet_list.append(newb)
		newb.tree_exiting.connect(delete_bullet.bind(newb))
		start_velo=2500
		newb.get_node("BulletScript").bounce_count=2
		newb.velocity=2200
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
	
		
		
		
	
	#var script=newb.get_node("BulletScript")
	#script.connected.connect(bullet_connect.bind(newb))
@onready var ray_cast_2d = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/RayCast2D"
@onready var marker_2d = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/Marker2D"
var burning_bullet_list=[]

func delete_bullet(bullet):
	burning_bullet_list.erase(bullet)
