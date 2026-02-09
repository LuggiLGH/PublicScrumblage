extends Node
@onready var ball = $".."
@onready var rotater = $"../Rotater"
var rot_lock=null
var sc:StatController
@onready var meter_manager = $"../MeterManager"
@onready var shootpoint = $"../Rotater/WeaponHolder/WeaponFlipper/Shootpoint"

var bullet_res = load("res://Balls/Fighters/Vicky/VickBullet.tscn")
var counter:float=0.0
var rand_wait:float=0.75+randf()*2.5
func _ready():
	sc=ball.stat_controller

func _physics_process(delta):
	if ball.freezed==true:
		return
	reload_anim.rotation_degrees+=360*delta
	
	meter_manager.gain_meter(3.5*delta) 
	
	counter+=delta
	if counter>0.75+rand_wait and shooting==false and reloading==false:
		rand_wait=randf()*2.5
		counter=0.0
		shoot()
	
	if rot_lock!=null:
		rotater.rotation = lerp_angle(rotater.rotation,rot_lock , 0.12)

		
		
func reload():
	reload_anim.visible=true
	reloading=true
	await STimer.delay(4.2)
	reload_anim.visible=false
	reloading=false
	update_ammo(4)
	
@onready var reload_anim = $"../StatsUI/BallStatDisplay/Reload"
var shooting=false
var reloading=false
var ammo=4
@onready var ammo_display = $"../StatsUI/BallStatDisplay/Ammo"

func update_ammo(val):
	ammo=val
	for i in ammo_display.get_children():
		if int(i.name)>ammo:
			i.visible=false
		else:
			i.visible=true
	

func shoot():
	shooting=true
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT.rotated(rotater.rotation)
	rot_lock = dir.angle()
	
	var diff = wrapf(rot_lock - rotater.rotation, -PI, PI)
	if sign(sc.get_stat("Rotater.angular_velocity"))!=sign(diff):
		rotater.flipper()
	
	sc.set_base_stat("Rotater.rotation_rate",0.01)
	sc.set_base_stat("Rotater.bounce_spin_boost",0.0)
	sc.set_base_stat("Rotater.angular_velocity",sign(sc.get_stat("Rotater.angular_velocity")))

	await STimer.delay(0.2)
	
	if !Global.can_act(ball):
		shoot_end()
		return
		
	update_ammo(ammo-1)
	shoot_bullet(0.0)
	shoot_bullet(0.03+randf()*0.01)
	shoot_bullet(-0.03-randf()*0.01)
	shoot_bullet(0.175+randf()*0.02)
	shoot_bullet(-0.175-randf()*0.02)
	await STimer.delay(0.05)
	shoot_end()
		


func shoot_bullet(rot_offset):
	
	SoundQueue.play("res://Sounds/layered-gunshot-7_A_minor.wav",1,0.5)
	var dir =Vector2.RIGHT.rotated(rotater.rotation+rot_offset)
	var newb = bullet_res.instantiate()
	ball.get_parent().add_child(newb)
	newb.hitstop_effect(ball.freezed)
	newb.team=ball.team
	newb.set_velocity(dir*(2000-500*randf()))
	newb.global_position=shootpoint.global_position
	
	#var script=newb.get_node("BulletScript")
	#script.connected.connect(bullet_connect.bind(newb))


func shoot_end():
	shooting=false
	rot_lock=null
	sc.set_base_stat("Rotater.rotation_rate",2)
	sc.set_base_stat("Rotater.bounce_spin_boost",4.0)
	if ammo<=0:
		reload()
