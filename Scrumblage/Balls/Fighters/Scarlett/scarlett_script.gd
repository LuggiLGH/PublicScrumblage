extends BehaviourScript
@onready var gun_sprite = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Gun"
@onready var knife_sprite = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Knife"

@onready var rotater = $"../Rotater"
@onready var meter_manager:MeterManager = $"../MeterManager"

var bullet_res = load("res://Balls/Fighters/Scarlett/ScarletBullet.tscn")

var mode="GUN"
var counter:float=0.0

func _ready():
	super()
	#lazer_area.visible=false
	ball.bounce.connect(bounced)
	sc=ball.stat_controller
	EventManager._successfully_damaged_.connect(hit)
	await get_tree().physics_frame
	gun_mode()


func hit(data):
	var attacker = data.get("ATTACKER",null)
	var victim = data.get("VICTIM")
	var id = data.get("ID",null)
	var crit = data.get("CRIT",false)
	if attacker==ball:
		if id == "SCARSTAB":
			var effects = StatusEffectManager.get_effects(victim)
			if !effects.has("MARKEDFORDEATH"):
				return
			var mfd = effects["MARKEDFORDEATH"]
			var strength = mfd.counter
			mfd.delete()
			print(strength)
			EventManager.hit.emit({"VICTIM":victim,
			"TYPE":"STATUS_EFFECT","CRIT_CHANCE":1.0,"CRIT_MULTIPLIER":2.0,"DAMAGE":5*strength,"HITSTOP_OVERRIDE":0.01,"SFX":"res://Sounds/church-bell_C_major.wav"})
			HitstopManager.set_histop(0.2)

func bounced():
	meter_manager.gain_meter(20)
	if meter_manager.meter>=meter_manager.max_meter and dashing==false:
		meter_manager.clear_meter()
		if mode=="GUN":
			knife_mode()
		else:
			gun_mode()

func _physics_process(delta):
	if ball.freezed==true:
		return
	
	counter+=delta
	if counter>3.85:
		counter=0.0
		if mode=="GUN":
			shoot()
		else:
			dash()

var dashing=false
func dash():
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT.rotated(rotater.rotation)
	var rot_lock = dir.angle()
	var diff = wrapf(rot_lock - rotater.rotation, -PI, PI)
	if sign(sc.get_stat("Rotater.angular_velocity"))!=sign(diff):
		rotater.flipper()
	
	sc.set_base_stat("Rotater.locked",true)
		
	Global.rotate_to(rotater,rot_lock,0.12)
	ball.set_velocity(ball.get_velocity().normalized())
	await STimer.delay(0.12)
	
	if !Global.can_act(ball):
		sc.set_base_stat("Rotater.locked",false)
		return
		
	ball.set_velocity(dir*(1800))
	
	sc.set_base_stat("HitboxDamager.damage",8)
	weapon_hitbox.id="SCARSTAB"
	dashing=true
	await STimer.delay(0.4)
	dashing=false
	
	sc.set_base_stat("HitboxDamager.damage",5)
	weapon_hitbox.id=""
	sc.set_base_stat("Rotater.locked",false)
	
	
	return

func shoot():
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT.rotated(rotater.rotation)
	var rot_lock = dir.angle()
	var diff = wrapf(rot_lock - rotater.rotation, -PI, PI)
	if sign(sc.get_stat("Rotater.angular_velocity"))!=sign(diff):
		rotater.flipper()
		
	Global.rotate_to(rotater,rot_lock,0.12)
	
	sc.set_base_stat("Rotater.locked",true)
	await STimer.delay(0.13)
	sc.set_base_stat("Rotater.locked",false)
	
	if !Global.can_act(ball):
		return
	
	ball.add_velocity(-dir*350)
	
	SoundQueue.play("res://Sounds/layered-gunshot-7_A_minor.wav",1,0.1)
	dir =Vector2.RIGHT.rotated(rotater.rotation)
	var newb = bullet_res.instantiate()
	ball.get_parent().add_child(newb)
	newb.hitstop_effect(ball.freezed)
	newb.team=ball.team
	newb.set_velocity(dir*1750)
	newb.global_position=$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".global_position
	


@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"

func knife_mode():
	$"../Sneaky".aggress=true
	mode="KNIFE"
	weapon_hitbox.id=""
	knife_sprite.visible=true
	gun_sprite.visible=false
	sc.set_base_stat("HitboxDamager.damage",5)
	sc.set_base_stat("Rotater.cleave",true)
	sc.set_base_stat("Rotater.rotation_rate",5)
	sc.set_base_stat("Rotater.normalizer_rate",13)

func gun_mode():
	$"../Sneaky".aggress=false
	weapon_hitbox.id=""
	mode="GUN"
	knife_sprite.visible=false
	gun_sprite.visible=true
	sc.set_base_stat("HitboxDamager.damage",2)
	sc.set_base_stat("Rotater.cleave",false)
	sc.set_base_stat("Rotater.rotation_rate",2)
	sc.set_base_stat("Rotater.normalizer_rate",20)
	
	
	
