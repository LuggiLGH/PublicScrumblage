extends BehaviourScript
@onready var rotater = $"../Rotater"

var counter=0.0
var shot_count=20
var current_shoots = 0
var bullet_res = load("res://Balls/Fighters/MGG/MggBullet.tscn")
@onready var cd = $"../StatsUI/BallStatDisplay/BattleBar/CD"

var rot_lock=null
var active=false
@onready var meter_manager = $"../MeterManager"
var rot_spin
var base_rotation
func _ready():
	super()
	#lazer_area.visible=false
	sc=ball.stat_controller
	EventManager._successfully_damaged_.connect(hit)
	#$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/ClashBouncer".clash.connect(clash_inc)
	#EventManager.status_effected.connect(status_lazer)
	meter_manager.meter_full.connect(overclock)
	rot_spin=rotater.bounce_spin_boost
	base_rotation = rotater.rotation_rate
	

	
func hit(data):
	var attacker = data.get("ATTACKER",null)
	var victim = data.get("VICTIM",null)
	var id = data.get("ID",null)
	var crit = data.get("CRIT",false)
	var type = data.get("TYPE")
	if victim==ball:
		if type!="STATUS_EFFECT":
			if !heat_active:
				speed_stacks=0
	if burning_bullet_list.has(attacker):
		StatusEffectManager.set_effect(victim,"BURNING",2)
	if attacker == ball and meter_manager.meter>50.0:
		StatusEffectManager.set_effect(victim,"BURNING",1)
		

var min_delay = 0.075
	

var heat_active=false

func overclock():
	active=true
	heat_active=true
	weapon.modulate=Color("fc835b")
	current_shoots=0.0
	await get_tree().process_frame

func overclock_end():
	active=false
	heat_active=false
	speed_stacks=0

var cooldown = 0.9
var speed_stacks=0
var fastest_rate=0.225
var overclock_rate=0.15
var accel_rate = 1.4
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	
	
	speed_stacks+=accel_rate*delta
	var bullet_needed=12.0
	if !heat_active:
		#meter_manager.gain_meter(4.5*delta) 
		counter+=delta
		if counter>lerp(cooldown,fastest_rate,min(1.0,(speed_stacks/bullet_needed))):
			shoot_bullet()
			counter=0.0
			ball.stat_controller.set_base_stat("Rotater.bounce_spin_boost", max(0.1,rot_spin*(1.0-min(1,speed_stacks/bullet_needed))))
			ball.stat_controller.set_base_stat("Rotater.rotation_rate", max(0.1,base_rotation*(1.0-min(1,speed_stacks/bullet_needed))))
		meter_manager.lose_meter(3*delta)
		weapon.modulate=Color(1.0, 1.0, 1.0, 1.0).lerp(Color("fc835b"),0.75*(meter_manager.meter/meter_manager.max_meter))
	
	else:
		meter_manager.lose_meter(20*delta)
		counter+=delta
		if counter>overclock_rate:
			shoot_bullet(true)
			counter=0.0
			ball.stat_controller.set_base_stat("Rotater.bounce_spin_boost", max(0.1,rot_spin*(1.0-min(1,speed_stacks/10.0))))
		if meter_manager.meter<=0.0:
			overclock_end()
		
		#meter_manager.lose_meter(1*delta)
	
	cd.value=100*min(1,(speed_stacks/10.0))
	

@onready var weapon = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon"

func set_shot_count(val):
	
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Node2D/Count".text=str(shot_count)
	
func scale_val():
	return pow((min(float(shot_count),20)/20.0),2)

func shoot_bullet(burning=false):
	if !heat_active:
		meter_manager.gain_meter(3)
	SoundQueue.play("res://Sounds/layered-gunshot-7_A_minor.wav",1.2,0.4)
	set_shot_count(shot_count-1)
	var dir =Vector2.RIGHT.rotated(rotater.rotation)
	var newb = bullet_res.instantiate()
	ball.get_parent().add_child(newb)
	newb.hitstop_effect(ball.freezed)
	newb.set_team(ball.team)
	newb.set_velocity(dir*1250)
	if burning:
		newb.modulate = Color("fc835b")
		burning_bullet_list.append(newb)
		newb.tree_exiting.connect(delete_bullet.bind(newb))
		
	ball.add_velocity(-dir * 250)
	if abs(rotater.angular_velocity)<=3:
		rotater.add_a_velocity(1.2)
			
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
