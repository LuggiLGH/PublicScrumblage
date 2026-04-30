extends BehaviourScript
@onready var rotater = $"../Rotater"
@onready var rotater_2 = $"../Rotater2"
@onready var rotater_3 = $"../Rotater3"
var weapon_index=1
@onready var meter_manager = $"../MeterManager"
@onready var odachi = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Odachi"
@onready var odachi_active = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/OdachiActive"
const ROCK = preload("uid://ch5qgkujeyu5c")
@onready var wall_cast = $"../WallCast"
const HONG_SPEAR = preload("uid://c6rphkruglopp")

func _ready():
	super()
	ball.data_transfer.connect(check_s)
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".hit_weapon.connect(clashed)
	$"../Rotater2/WeaponHolder/WeaponFlipper/WeaponHitbox".hit_weapon.connect(clashed)
	$"../Rotater3/WeaponHolder/WeaponFlipper/WeaponHitbox".hit_weapon.connect(clashed)

func clashed(area):
	StatusEffectManager.set_effect(ball,"COMBO",10)


func check_s(data):
	if !installed:
		if data.get("ID","")=="UPDATE_COMBO":
			if data.get("RANK",1)!=5:
				return
				
			EventManager.special_move(ball,load("res://Balls/Fighters/Hong/DAEMON_INSTALL.png"),"res://Balls/Fighters/Hong/RADIO.mp3")
			$"../Visuals/Install".visible=true
			installed=true
	else:
		if data.get("ID","")=="UPDATE_COMBO":
			if data.get("RANK",1)<4:
					
				$"../Visuals/Install".visible=false
				installed=false
		

var installed=false
	
	
func spear_special():
	set_spear(0.3)
	set_spear(0.15)
	set_spear(0.0)
	set_spear(-0.15)
	set_spear(-0.3)

func set_spear(angle_offset):
	wall_cast.global_position=ball.global_position
	wall_cast.target_position= Vector2.RIGHT.rotated(rotater_2.rotation_degrees+angle_offset)*2000
	wall_cast.force_raycast_update()
	var coll_point=wall_cast.get_collision_point()
	if coll_point:
		var new_spear = spawn_thing(HONG_SPEAR)
		
		spear_lifetime(new_spear)
		new_spear.global_position=coll_point
		var norm=wall_cast.get_collision_normal()
		
		new_spear.get_node("WeaponHitbox").rotation_degrees=rad_to_deg(norm.angle())
	
var spawnables=[]

func spear_lifetime(spear):
	await delay(5.0)
	if !is_instance_valid(spear):
		return
	spear.stat_controller.set_base_stat(".collision_disabled",true)
	var t = create_tween()
	t.tween_property(spear,"modulate:a",0.0,1.0)
	await t.finished
	
	if !is_instance_valid(spear):
		return
	spear.queue_free()


func rock_throw():
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO or true:
		dir = Vector2.RIGHT.rotated(rotater.rotation)
	var newf = spawn_thing(ROCK)

	newf.set_velocity(dir*850)
	newf.global_position=$"../Rotater3/WeaponHolder/WeaponFlipper/WeaponHitbox".global_position
	
	ball.set_velocity(-dir*800)

func cycle_weapons():
	var r_value
	if rotater.visible:
		r_value=rotater.rotation
		
	elif rotater_2.visible:
		r_value=rotater_2.rotation
		
	elif rotater_3.visible:
		r_value=rotater_3.rotation
		
	rotater.rotation=r_value
	rotater_2.rotation=r_value
	rotater_3.rotation=r_value
	
	
	var new_val=randi_range(1,3)
	while new_val==weapon_index:
		new_val=randi_range(1,3)
	
	SoundQueue.play("res://Balls/Fighters/Hong/Swap.wav")
	$"../CPUParticles2D".emitting=true
	weapon_index=new_val
	match weapon_index:
		1:
			rotater.visible=true
			rotater_2.visible=false
			rotater_3.visible=false
			sc.set_base_stat("Hitbox.collision_disabled",false)
			sc.set_base_stat("Hitbox2.collision_disabled",true)
			sc.set_base_stat("Hitbox5.collision_disabled",true)
			sc.set_base_stat("Hitbox3.collision_disabled",true)
			ODACHI_SPECIAL()
		2:
			rotater.visible=false
			rotater_2.visible=true
			rotater_3.visible=false
			sc.set_base_stat("Hitbox.collision_disabled",true)
			sc.set_base_stat("Hitbox2.collision_disabled",false)
			sc.set_base_stat("Hitbox5.collision_disabled",false)
			sc.set_base_stat("Hitbox3.collision_disabled",true)
			spear_special()
		3:
			rotater.visible=false
			rotater_2.visible=false
			rotater_3.visible=true
			sc.set_base_stat("Hitbox.collision_disabled",true)
			sc.set_base_stat("Hitbox2.collision_disabled",true)
			sc.set_base_stat("Hitbox5.collision_disabled",true)
			sc.set_base_stat("Hitbox3.collision_disabled",false)
			rock_throw()


var odachi_timer:float=0.0
func ODACHI_SPECIAL():
	SoundQueue.play("res://Sounds/wind-slash-sfx_A.wav")
	rotater.set_a_velocity(rotater.spin_dir*23)
	odachi.visible=false
	odachi_active.visible=true
	
	sc.add_modifier("Hitprocessor.knockback_scale",1,0.0,"ODACHISPECIAL")
	sc.add_modifier("Ball.velocity",1,0.4,"ODACHISPECIAL")
	sc.add_modifier("ClashBouncer.ignore_clash",2,true,"ODACHISPECIAL")
	sc.add_modifier("HitboxDamager.damage",0,1,"ODACHISPECIAL")
	sc.add_modifier("Hitbox.tick_wait",2,0.2,"ODACHISPECIAL")
	sc.add_modifier("HitboxDamager.knockback",2,0,"ODACHISPECIAL")
	sc.add_modifier("Rotater.normalizer_rate",0,3,"ODACHISPECIAL")
	sc.add_modifier("HitboxDamager.self_knockback",2,0.0,"ODACHISPECIAL")
	sc.add_modifier("Mood.disabled",2,true,"ODACHISPECIAL")
	sc.add_modifier("Ball.mass",2,9,"ODACHISPECIAL")
	odachi_timer=1
	
	after_imager.active=true
	ball.set_velocity(Global.dir_closest_ball(ball)*1400)

@onready var after_imager: Node = $AfterImager

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	
	if victim.is_in_group("AntiInteract"):
		return
		
	if attacker==ball or spawn_list.has(attacker):
		if attacker.team!=ball.team:
			return
		var scaler=1.0
		
		if !victim.is_in_group("Main"):
			scaler=Global.ALT_SCALE
			
		StatusEffectManager.set_effect(ball,"COMBO",dmg*10*scaler)
		
		if attacker.is_in_group("HongSpearBit"):
			attacker.queue_free()
		
	if victim==ball:
		dmg*=1
		var effects = StatusEffectManager.get_effects(ball)
		var eff = effects.get("COMBO",null)
		if eff != null:
			eff.hurted(dmg)

func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	
	var effects = StatusEffectManager.get_effects(ball)
	var eff = effects.get("COMBO",null)
	var gain = 1.0/5.0
	if eff != null:
		gain=(eff.current_rank)/5.0
	
	gain=pow(gain,2.5)
	gain=gain*33+2
	meter_manager.gain_meter(gain*delta)
	
	if odachi_timer>0.0:
		odachi_timer-=delta
		if odachi_timer<=0.0:
			odachi.visible=true
			odachi_active.visible=false
			sc.remove_modifier("ODACHISPECIAL")
			
			after_imager.active=false
	
	
	if odachi_timer>0.0:
		return
	if meter_manager.is_full():
		cycle_weapons()
		meter_manager.clear_meter()
