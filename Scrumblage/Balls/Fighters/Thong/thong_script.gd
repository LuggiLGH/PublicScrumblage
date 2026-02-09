extends Node
@onready var ball = $".."
@onready var meter_manager:MeterManager = $"../MeterManager"
var sc:StatController
var active = false
var triggered=false
@onready var weapon = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon"
@onready var weapon_2 = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon2"
@onready var rotater = $"../Rotater"
@onready var hitbox_damager = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/HitboxDamager"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"



func _ready():
	EventManager._successfully_damaged_.connect(hit_check)
	weapon_hitbox.hit_weapon.connect(clash_gain.unbind(1))
	sc=ball.stat_controller
	meter_manager.meter_full.connect(charge)

func clash_gain():
	if active:
		return
	meter_manager.gain_meter(7.5)

func hit_check(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var critcheck = data["CRIT"]
	if attacker==ball:
		var str=3
		if critcheck:
			str=9
		StatusEffectManager.create_effect(victim,"ELECTRO",str)
		
		if !active:
			
			if victim.group!="Main":
				return
			meter_manager.gain_meter(20)
		else:
			await STimer.delay(0.35)
			if !active or !Global.can_act(ball):
				return
			meter_manager.lose_meter(100)
			charge_end()
			
		
func charge():
	if active==true or triggered==true:
		return
	triggered=true
	sc.set_base_stat("Mood.trigger_chance",0)
	await STimer.delay(0.8)
	if !Global.can_act(ball):
		return
	active=true
	weapon.visible=false
	weapon_2.visible=true
	$"../Rotater/WeaponHolder".position=Vector2(20,0)
	sc.set_base_stat("Ball.velocity",1050)
	sc.set_base_stat("Rotater.rotation_rate",0.01)
	sc.set_base_stat("Rotater.normalizer_rate",100)
	sc.set_base_stat("Rotater.bounce_spin_boost",0.0)
	sc.set_base_stat("Rotater.flipper_min",0.0)
	sc.set_base_stat("ClashBouncer.disable",true)
	sc.set_base_stat("Rotater.cleave",true)
	sc.set_base_stat("HitboxDamager.knockback",400.0)
	sc.set_base_stat("HitboxDamager.self_knockback",0.0)
	sc.set_base_stat("HitboxDamager.crit_chance",1)
	
	ball.set_velocity(Vector2.RIGHT.rotated(rotater.rotation) * ball.get_velocity().length())
	
	
	
func charge_end():
	$"../Rotater/WeaponHolder".position=Vector2(76,0)
	triggered=false
	active=false
	weapon.visible=true
	weapon_2.visible=false
	sc.set_base_stat("Ball.velocity",500)
	sc.set_base_stat("Rotater.rotation_rate",1.2)
	sc.set_base_stat("Rotater.normalizer_rate",5)
	sc.set_base_stat("Rotater.bounce_spin_boost",2.7)
	sc.set_base_stat("Rotater.flipper_min",11.5)
	sc.set_base_stat("Rotater.cleave",false)
	sc.set_base_stat("ClashBouncer.disable",false)
	sc.set_base_stat("HitboxDamager.self_knockback",100.0)
	sc.set_base_stat("HitboxDamager.knockback",100.0)
	sc.set_base_stat("HitboxDamager.crit_chance",0.065)
	sc.set_base_stat("Mood.trigger_chance",0.2)


func _physics_process(delta):
	if ball.freezed==true:
		return
	if active:
		var val = ball.get_velocity().angle()
		
		rotater.rotation = lerp_angle(rotater.rotation, val, 0.125)
		
		meter_manager.lose_meter(1)
		if meter_manager.meter<=0:
			charge_end()
			
	else:
		
		meter_manager.gain_meter(5*delta) 

	
	
