extends Node
var level = 1
@onready var lv = $"../StatsUI/BallStatDisplay/LV"
@onready var ball = $".."
@onready var meter_manager = $"../MeterManager"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponHitbox"
@onready var rotater = $"../Rotater"

@onready var hit_processor = $"../HitProcessor"
var stat_controller:StatController

var f_res=load("res://Balls/Fighters/Hiro/Fireball.tscn")
var counter:float=0.0
var fb_dmg=2
func _ready():
	stat_controller=ball.stat_controller
	EventManager._successfully_damaged_.connect(big_gain)
	ball.bounce.connect(mini_gain)
	weapon_hitbox.hit_weapon.connect(mid_gain)
	meter_manager.meter_full.connect(level_up)
	hit_processor.damaged.connect(dmg_gain.unbind(1))
	EventManager.critter.connect(crit_effect)
	
func crit_effect(critter:BallBodyBase):
	if critter==ball:
		meter_manager.gain_meter(25*level_scaler())
		
	
func dmg_gain(dmg):
	meter_manager.gain_meter(dmg*2*level_scaler())
	
func level_scaler()->float:
	var scale=1.0
	if level!=3:
		scale=pow(float(3-level)/3.0,1.3)
		
	return scale
	
func mini_gain():
	meter_manager.gain_meter(2*level_scaler())
	
func mid_gain(area):
	meter_manager.gain_meter(6*level_scaler())
	
		
func big_gain(data):
	
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==ball:
		meter_manager.gain_meter(25*level_scaler())

##Fireball hit
func fhit(fball):
	if fball.team==ball.team:
		meter_manager.gain_meter(35*level_scaler())
	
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
		newf.team=ball.team
		newf.set_velocity(dir*550)
		newf.global_position=ball.global_position
	
func level_up():
	if level<3:
		level+=1
		lv.text="LV:"+str(level)
		if level==2:
			fb_dmg=4
			meter_manager.clear_meter()
			stat_controller.set_base_stat("WeaponHolder.scale",Vector2(1.35,1.35))
			stat_controller.set_base_stat("HitboxDamager.damage",9)
			stat_controller.set_base_stat("HitboxDamager.crit_chance",0.075)
		
			stat_controller.set_base_stat("Ball.velocity",550)
			stat_controller.set_base_stat("Ball.bounce_speed_boost",310)
			stat_controller.set_base_stat("Rotater.bounce_spin_boost",6)
			stat_controller.set_base_stat("Rotater.rotation_rate",3.5)

			
		if level==3:
			stat_controller.set_base_stat("WeaponHolder.scale",Vector2(1.85,1.85))
			stat_controller.set_base_stat("HitboxDamager.damage",12)
			stat_controller.set_base_stat("HitboxDamager.crit_chance",0.075)
			stat_controller.set_base_stat("HitboxDamager.self_knockback",0.0)
			stat_controller.set_base_stat("HitboxDamager.crit_chance",0.15)
		
			stat_controller.set_base_stat("Ball.velocity",550)
			stat_controller.set_base_stat("Ball.bounce_speed_boost",375)
			stat_controller.set_base_stat("Rotater.bounce_spin_boost",8)
			stat_controller.set_base_stat("Rotater.rotation_rate",2)
			stat_controller.set_base_stat("Rotater.normalizer_rate",11)
			stat_controller.set_base_stat("Rotater.cleave",true)
			
			stat_controller.set_base_stat("Mood.trigger_chance",0.4)
			fb_dmg=6
			$"../Rotater/WeaponHolder/WeaponHitbox/WeaponVisual/Weapon".visible=false
			$"../Rotater/WeaponHolder/WeaponHitbox/WeaponVisual/WeaponMax".visible=true
	
