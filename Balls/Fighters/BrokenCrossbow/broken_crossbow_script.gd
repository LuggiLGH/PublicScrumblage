extends BehaviourScript

var bullet_res = load("res://Balls/Fighters/BrokenCrossbow/brokencrossbow_arrow.tscn")

func _ready():
	super()
	%Looper.trigger.connect(fire)
	%Looper2.trigger.connect(change_mode)

func fire():
	var rngval = randf()
	if rngval < (3.0/6.0):
		normal_shot()
	elif rngval < (4.0/6.0):
		quick_shot()
	elif rngval < (5.0/6.0):
		slow_shot()
	elif rngval < (6.0/6.0):
		twin_shot()

var normspeed = 900
var slowspeed = normspeed/2.0
var fastspeed = normspeed*5
func normal_shot():
	var newb=spawn_thing(bullet_res)
	newb.global_position = %ShootSpot.global_position
	newb.set_velocity(Vector2.RIGHT.rotated(%WeaponHolder.global_rotation)*normspeed)

func slow_shot():
	var newb=spawn_thing(bullet_res)
	newb.global_position = %ShootSpot.global_position
	newb.set_velocity(Vector2.RIGHT.rotated(%WeaponHolder.global_rotation)*normspeed)
	
func quick_shot():
	var newb=spawn_thing(bullet_res)
	newb.global_position = %ShootSpot.global_position
	newb.set_velocity(Vector2.RIGHT.rotated(%WeaponHolder.global_rotation)*fastspeed)
	ball.add_velocity(-Vector2.RIGHT.rotated(%WeaponHolder.global_rotation)*800)

func twin_shot():
	var newb=spawn_thing(bullet_res)
	newb.global_position = %ShootSpot.global_position
	newb.set_velocity(Vector2.RIGHT.rotated(%WeaponHolder.global_rotation)*normspeed)
	await delay(0.2)
	newb=spawn_thing(bullet_res)
	newb.global_position = %ShootSpot.global_position
	newb.set_velocity(Vector2.RIGHT.rotated(%WeaponHolder.global_rotation)*normspeed)
	
	
var normrot = 3
var randmode=false
func change_mode():
	randmode=false
	%GunRotater.aiming=false
	%WeaponHolder.rotation_degrees=0
	var rngval = randf()
	if rngval < (1.0/6.0):
		sc.set_base_stat("Rotater.rotation_rate",normrot)
	elif rngval < (2.0/6.0):
		sc.set_base_stat("Rotater.rotation_rate",normrot*3)
	elif rngval < (3.0/6.0):
		sc.set_base_stat("Rotater.rotation_rate",0)
	elif rngval < (4.0/6.0):
		randmode=true
	elif rngval < (5.0/6.0):
		%GunRotater.aiming=true
		%WeaponHolder.rotation_degrees=-90*7/20
