extends BehaviourScript
@onready var meter_manager:MeterManager = $"../MeterManager"
var active = false
var triggered=false
@onready var weapon = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon"
@onready var weapon_2 = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon2"
@onready var rotater = $"../Rotater"
@onready var hitbox_damager = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/HitboxDamager"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"

func _ready():
	super()
	EventManager._successfully_damaged_.connect(hit_check)
	weapon_hitbox.hit_weapon.connect(clash_gain.unbind(1))
	sc=ball.stat_controller
	meter_manager.meter_full.connect(charge)
	EventManager.status_effected.connect(status_handle)
	
	
func status_handle(data):
	var victim = data["VICTIM"]
	var type = data["EFFECT"]
	var strength = data["STRENGTH"]
	if victim==ball:

		if strength != -1:
			if type =="SLEEPING":
				print("HIHIHIHI")
				sc.set_base_stat("HitProcessor.immune",false)
		else:
			
			if type =="SLEEPING":
				sc.set_base_stat("HitProcessor.immune",active)
				



func clash_gain():
	if active:
		return
	#meter_manager.gain_meter(7.5)

var charge_hit_list=[]

func hit_check(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var critcheck = data["CRIT"]
	if attacker==ball:
		var str=3
		if critcheck:
			if active:
				if !charge_hit_list.has(victim):
					str=9
					charge_hit_list.append(victim)
			else:
				str=6
		StatusEffectManager.set_effect(victim,"ELECTRO",str)
		
		
		if victim.is_in_group("AntiInteract"):
			return
		
		if !active:
			return
		elif victim.is_in_group("Main"):
			await STimer.delay(0.6)
			if !active or !Global.can_act(ball):
				return
			meter_manager.lose_meter(100)
			charge_end()
			
		
func charge():
	if active==true or triggered==true:
		return
	charge_hit_list.clear()
	triggered=true
	sc.set_base_stat("Mood.trigger_chance",0)
	await STimer.delay(0.4)
	SoundQueue.play("res://Sounds/acceleration-sfx_G_minor.wav")
	await STimer.delay(0.4)
	
	if !Global.can_act(ball):
		return
		
	
	ball.set_velocity(Vector2.RIGHT.rotated(rotater.rotation) * ball.get_velocity().length())
	charge_start()
	
func charge_start():
	$"../Rotater/WeaponHolder".position=Vector2(20,0)
	sc.set_base_stat("HitProcessor.immune",true)
	active=true
	weapon.visible=false
	weapon_2.visible=true
	sc.set_base_stat("Ball.velocity",1050)
	sc.set_base_stat("Rotater.rotation_rate",0.01)
	sc.set_base_stat("Rotater.normalizer_rate",100)
	sc.set_base_stat("Rotater.bounce_spin_boost",0.0)
	sc.set_base_stat("Rotater.flipper_min",0.0)
	sc.set_base_stat("ClashBouncer.disable",true)
	sc.set_base_stat("Rotater.cleave",true)
	sc.set_base_stat("HitboxDamager.damage",6.0)
	sc.set_base_stat("HitboxDamager.knockback",400.0)
	sc.set_base_stat("HitboxDamager.self_knockback",500.0)
	sc.set_base_stat("HitboxDamager.crit_chance",1)
	
	
	
func charge_end():
	$"../Rotater/WeaponHolder".position=Vector2(76,0)
	sc.set_base_stat("HitProcessor.immune",false)
	triggered=false
	active=false
	weapon.visible=true
	weapon_2.visible=false
	sc.set_base_stat("Ball.velocity",500)
	sc.set_base_stat("Rotater.rotation_rate",1)
	sc.set_base_stat("Rotater.normalizer_rate",7)
	sc.set_base_stat("Rotater.bounce_spin_boost",2.7)
	sc.set_base_stat("Rotater.flipper_min",10)
	sc.set_base_stat("Rotater.cleave",false)
	sc.set_base_stat("ClashBouncer.disable",false)
	sc.set_base_stat("HitboxDamager.damage",3.0)
	sc.set_base_stat("HitboxDamager.self_knockback",150.0)
	sc.set_base_stat("HitboxDamager.knockback",100.0)
	sc.set_base_stat("HitboxDamager.crit_chance",0.065)
	sc.set_base_stat("Mood.trigger_chance",0.2)


func _physics_process(delta):
	if ball.freezed==true:
		return
	if active:
		var val = ball.get_velocity().angle()
		
		rotater.rotation = lerp_angle(rotater.rotation, val, 0.125)
		
		meter_manager.lose_meter(35*delta)
		if meter_manager.meter<=0:
			charge_end()
			
	else:
		
		meter_manager.gain_meter(5.5*delta) 

	
	
