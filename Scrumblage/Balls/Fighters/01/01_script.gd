extends BehaviourScript
@onready var rotater = $"../Rotater"

var counter=0.0
var shot_count=3
var bullet_res = load("res://Balls/Fighters/01/01Bullet.tscn")

var rot_lock=null
var active=false
var lazering=false
@onready var lazer_collision = $"../Rotater/LazerArea/CollisionShape2D"
@onready var lazer_area = $"../Rotater/LazerArea"



func _ready():
	super()
	lazer_area.visible=false
	sc=ball.stat_controller
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/ClashBouncer".flip.connect(clash_inc)
	EventManager.status_effected.connect(status_lazer)
	
	
func status_lazer(data):
	var victim = data["VICTIM"]
	var type = data["EFFECT"]
	var strength = data["STRENGTH"]
	if victim==ball:

		if strength != -1:
			if sc.get_stat("BehaviourScript.behaviour_active")==false:
				lazer_area.visible=false
				$"../Rotater/LazerArea/CollisionShape2D".disabled=true
				sc.set_base_stat("LazerHitbox.collision_disabled",false)
		else:
			
			if sc.get_stat("BehaviourScript.behaviour_active")==true:
				lazer_area.visible=lazering
				$"../Rotater/LazerArea/CollisionShape2D".disabled=!lazering
				sc.set_base_stat("LazerHitbox.collision_disabled",!lazering)


func clash_inc():
	if rot_lock!=null:
		return
	set_shot_count(shot_count+1)

var lazer_hit=false
var burntick =0
func hit_process(data):
	var attacker = data.get("ATTACKER",null)
	var victim = data.get("VICTIM",null)
	var id = data.get("ID",null)
	var crit = data.get("CRIT",false)
	if attacker==ball:
		if id == "melee":
			var inc = 1
			if crit:
				inc = 2
			set_shot_count(shot_count+inc)
		#if id == "LAZER":
			#if !lazer_hit:
				#lazer_hit=true
				#burntick+=1
				#if burntick%2==0:
					#StatusEffectManager.set_effect(victim,"BURNING",1)
				#meter_manager.lose_meter(10)
		

func lazer():
	if active:
		return
	active=true
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Node2D/Count".visible=false
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT.rotated(rotater.rotation)
	rot_lock = dir.angle()
	
	sc.set_base_stat("Rotater.rotation_rate",0)
	sc.set_base_stat("Rotater.bounce_spin_boost",0.0)
	sc.set_base_stat("Ball.velocity",25)
	sc.set_base_stat("Mood.disabled",true)
	
	sc.set_base_stat("LazerHitbox.collision_disabled",false)
	counter=0.0
	lazer_scale = 0.0
	
	$"../Visuals/Lazering".visible=true
	$"../CPUParticles2D".emitting=true
	Global.rotate_to(rotater,rot_lock,0.8)
	SoundQueue.play("res://Sounds/laser-power-up_B_minor.wav",0.9,0.8)
	await STimer.delay(2.2)
	
	$"../CPUParticles2D".emitting=false
	rotater.aiming=true
	rotater.aim_speed=0.01
	if !Global.can_act(ball):
		lazer_end()
		return
	lazer_sound()
	
	lazer_collision.disabled=false
	lazering=true
	
	lazer_area.visible=true
	var tween := create_tween()
	tween.tween_property(self, "lazer_scale", 0.1, 0.15)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN)

	tween.tween_property(self, "lazer_scale", 1.2, 0.08)\
		.set_trans(Tween.TRANS_EXPO)\
		.set_ease(Tween.EASE_OUT)

	tween.tween_property(self, "lazer_scale", 1.0, 0.05)
	await tween.finished
	ball.set_velocity((ball.get_velocity()-Vector2.RIGHT.rotated(rotater.rotation)*500))
		
@onready var lazer_start = $"../LazerStart"
@onready var lazer_loop = $"../LazerLoop"
@onready var lazer_ender = $"../LazerEnd"

func lazer_sound():
	lazer_start.play()
	await lazer_start.finished
	lazer_loop.play()
	await lazer_loop.finished
	lazer_ender.play()


func lazer_end():
	
	sc.set_base_stat("LazerHitbox.collision_disabled",true)
	$"../LazerLoop".stop()
	rot_lock=null
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Node2D/Count".visible=true
	set_shot_count(3)
	rotater.aiming=false
	counter=0.0
	lazering=false
	$"../Visuals/Lazering".visible=false
	lazer_collision.disabled=true
	var retract_tween := create_tween()
	sc.set_base_stat("Rotater.rotation_rate",2.6)
	sc.set_base_stat("Rotater.bounce_spin_boost",10.0)
	sc.set_base_stat("Ball.velocity",500)
	sc.set_base_stat("Mood.disabled",false)
	retract_tween.tween_property(self, "lazer_scale", 0.01, 0.12)\
		.set_trans(Tween.TRANS_EXPO)\
		.set_ease(Tween.EASE_IN)
	await retract_tween.finished
	lazer_area.scale.y=0.01
	lazer_area.visible=false
	active=false

var lazer_scale = 0.0
@export var base_width := 0.8
@export var amplitude := 0.2
@export var speed := 28.0
@onready var meter_manager = $"../MeterManager"

var lazer_tick=0.0
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	
	if active:
		var t := Time.get_ticks_msec() / 1000.0
		var width = base_width + sin(t * speed) * amplitude
		width = width * lazer_scale
		lazer_area.scale.y=width
		lazer_tick+=delta
		#if lazer_tick>0.25 and behaviour_active:
			#lazer_tick=0.0
			#var zapped = lazer_area.get_overlapping_bodies()
			#for i in zapped:
				#lazer_area._on_body_entered(i)
			
		if lazering:
			meter_manager.lose_meter(30*delta)
			
			rotater.aim_speed=max(0.003,rotater.aim_speed-0.002*delta)
			if meter_manager.meter<=0:
				lazer_end()
	else:
		if meter_manager.meter==meter_manager.max_meter and lazering==false and rot_lock==null:
			lazer()
	
	if !active:
		meter_manager.gain_meter(3.5*delta) 
		counter+=delta
		if counter>4.25:
			shoot()
	
	if lazering:
		var dir = -Vector2.RIGHT.rotated(rotater.rotation)
		ball.add_velocity(dir*650*delta)

	lazer_hit=false

func bullet_connect(amt:float,bullet):
	if active:
		return
	if bullet.team==ball.team:
		meter_manager.gain_meter(amt)

func shoot():
	if active==true:
		return
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT.rotated(rotater.rotation)
	rot_lock = dir.angle()
	var diff = wrapf(rot_lock - rotater.rotation, -PI, PI)
	if sign(sc.get_stat("Rotater.angular_velocity"))!=sign(diff):
		rotater.flipper()
	
	sc.set_base_stat("Rotater.locked",true)
	sc.set_base_stat("Rotater.rotation_rate",0.01)
	sc.set_base_stat("Rotater.bounce_spin_boost",0.0)
	sc.set_base_stat("Rotater.angular_velocity",sign(sc.get_stat("Rotater.angular_velocity")))
		
	counter=0.0
	Global.rotate_to(rotater,rot_lock,0.2)
	await STimer.delay(0.1)
	
	if !Global.can_act(ball):
		shoot_end()
		return
			
	var shoot_amounts=shot_count
	for i in range(shoot_amounts):
		shoot_bullet()
		await STimer.delay(0.2)
		if !Global.can_act(ball):
			shoot_end()
			return
	shoot_end()
		
func shoot_end():
	
	sc.set_base_stat("Rotater.locked",false)
	rot_lock=null
	sc.set_base_stat("Rotater.rotation_rate",2.6)
	sc.set_base_stat("Rotater.bounce_spin_boost",10.0)

func set_shot_count(val):
	shot_count=3
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Node2D/Count".text=str(shot_count)
	
func scale_val():
	return pow((min(float(shot_count),20)/20.0),2)

func shoot_bullet():
	
	SoundQueue.play("res://Sounds/layered-gunshot-7_A_minor.wav",1,0.7)
	set_shot_count(shot_count-1)
	var dir =Vector2.RIGHT.rotated(rotater.rotation)
	var newb = bullet_res.instantiate()
	ball.get_parent().add_child(newb)
	newb.hitstop_effect(ball.freezed)
	newb.set_team(ball.team)
	newb.set_velocity(dir*1550)
	newb.global_position=$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".global_position
	
	var script=newb.get_node("BulletScript")
	script.connected.connect(bullet_connect.bind(newb))
