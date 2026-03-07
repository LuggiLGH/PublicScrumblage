extends BehaviourScript
var level = 1
@onready var lv = $"../StatsUI/BallStatDisplay/BattleBar/LV"
@onready var meter_manager = $"../MeterManager"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var rotater = $"../Rotater"

@onready var hit_processor = $"../HitProcessor"

var f_res=load("res://Balls/Fighters/Hiro/Fireball.tscn")
var counter:float=0.0
var fb_dmg=2
func _ready():
	super()
	sc=ball.stat_controller
	EventManager._successfully_damaged_.connect(big_gain)
	weapon_hitbox.hit_weapon.connect(mid_gain)
	meter_manager.meter_full.connect(level_up)
	hit_processor.damaged.connect(dmg_gain.unbind(1))
	EventManager.critter.connect(crit_effect)
	
	
func crit_effect(critter:BallBodyBase):
	if critter==ball:
		meter_manager.gain_meter(25*level_scaler())
		
	
func dmg_gain(dmg):
	meter_manager.gain_meter(dmg*level_scaler()*2)
	
func level_scaler()->float:
	var scale=1.0
	if level!=3:
		scale=pow(float(3-level)/3.0,1.3)
		
	return scale
	
	
func mid_gain(area):
	return
	meter_manager.gain_meter(10*level_scaler())
	
		
func big_gain(data):
	var big_gain_meter:float = 30.0
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==ball:
		if victim.is_in_group("AntiInteract"):
			return
		if !victim.is_in_group("Main"):
			meter_manager.gain_meter(big_gain_meter*Global.ALT_SCALE*level_scaler())
			
		else:
			meter_manager.gain_meter(big_gain_meter*level_scaler())

##Fireball hit
func fhit(amt:float,fball):
	if fball.team==ball.team:
		meter_manager.gain_meter(amt*level_scaler())
	
func _physics_process(delta):
	if ball.freezed==true:
		return
	counter+=delta
	
	if counter>8:
		counter=0.0
		
		var dir = Global.dir_closest_ball(ball)
		if dir == Vector2.ZERO:
			dir = Vector2.RIGHT.rotated(rotater.rotation)
		var newf = f_res.instantiate()
		ball.get_parent().add_child(newf)
		var fs=newf.get_node("FireballScript")
		fs.fb_dmg=fb_dmg
		fs.connected.connect(fhit.bind(newf))
		newf.hitstop_effect(ball.freezed)
		newf.set_team(ball.team)
		newf.set_velocity(dir*800)
		newf.global_position=ball.global_position
	
func level_up():
	if level<3:
		level+=1
		lv.text="LV:"+str(level)
		if level==2:
			fb_dmg=4
			meter_manager.clear_meter()
			sc.set_base_stat("WeaponHolder.scale",Vector2(1.35,1.35))
			sc.set_base_stat("HitboxDamager.damage",7)
			sc.set_base_stat("HitboxDamager.crit_chance",0.075)
		
			sc.set_base_stat("Ball.bounce_speed_boost",380)
			sc.set_base_stat("Rotater.bounce_spin_boost",6)
			sc.set_base_stat("Rotater.rotation_rate",3.5)
			popup_effect()
			
		if level==3:
			sc.set_base_stat("WeaponHolder.scale",Vector2(1.85,1.85))
			sc.set_base_stat("HitboxDamager.damage",10)
			sc.set_base_stat("HitboxDamager.crit_chance",0.075)
			sc.set_base_stat("HitboxDamager.self_knockback",0.0)
			sc.set_base_stat("HitboxDamager.crit_chance",0.12)
		
			sc.set_base_stat("Ball.bounce_speed_boost",420)
			sc.set_base_stat("Rotater.bounce_spin_boost",8)
			sc.set_base_stat("Rotater.rotation_rate",2)
			sc.set_base_stat("Rotater.normalizer_rate",11)
			sc.set_base_stat("Rotater.cleave",true)
			
			sc.set_base_stat("Mood.trigger_chance",0.3)
			fb_dmg=6
			$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon".visible=false
			$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/WeaponMax".visible=true
			popup_effect()
			
func popup_effect():
	return
