extends Node
var level = 1
@onready var lv = $"../StatsUI/BallStatDisplay/LV"
@onready var ball = $".."
@onready var meter_manager = $"../MeterManager"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponHitbox"
@onready var hit_flipper = $"../Rotater/WeaponHolder/WeaponHitbox/HitFlipper"
@onready var rotater = $"../Rotater"
@onready var hit_processor = $"../HitProcessor"

var f_res=load("res://Balls/Fighters/Hiro/Fireball.tscn")
var counter:float=0.0
var fb_dmg=2
func _ready():
	EventManager._successfully_damaged_.connect(big_gain.unbind(2))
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
	meter_manager.gain_meter(2.5*level_scaler())
	
func mid_gain(area):
	meter_manager.gain_meter(7.5*level_scaler())
	
		
func big_gain(attacker):
	if attacker==ball:
		meter_manager.gain_meter(25*level_scaler())

func fhit():
	meter_manager.gain_meter(35*level_scaler())
	
func _physics_process(delta):
	if ball.freezed==true:
		return
	counter+=delta
	if counter>8:
		counter=0.0
		
		var dir =Global.dir_closest_ball(ball, Vector2.RIGHT.rotated($"../Rotater".rotation))
		var newf = f_res.instantiate()
		ball.get_parent().add_child(newf)
		var fs=newf.get_node("FireballScript")
		fs.fb_dmg=fb_dmg
		fs.connected.connect(fhit)
		newf.hitstop_effect(ball.freezed)
		newf.team=ball.team
		newf.set_velocity(dir*500)
		newf.global_position=ball.global_position
	
func level_up():
	if level<3:
		level+=1
		meter_manager.clear_meter()
		lv.text="LV:"+str(level)
		if level==2:
			$"../Rotater/WeaponHolder".scale=Vector2(1.35,1.35)
			hit_flipper.damage=9
			fb_dmg=4
			ball.velocity=550
			ball.bounce_speed_boost=310
			rotater.rotation_rate=3.5
			hit_flipper.crit_chance=0.075
			
		if level==3:
			$"../Rotater/WeaponHolder".scale=Vector2(2,2)
			hit_flipper.damage=12
			fb_dmg=6
			ball.velocity=550
			ball.bounce_speed_boost=400
			rotater.rotation_rate=2
			rotater.bounce_spin_boost=9
			rotater.normalizer_rate=15
			rotater.cleave=true
			hit_flipper.self_knockback=0.0
			hit_flipper.crit_chance=0.15
			$"../Aggressive".trigger_chance=0.5
			$"../Rotater/WeaponHolder/WeaponHitbox/WeaponVisual/Weapon".visible=false
			$"../Rotater/WeaponHolder/WeaponHitbox/WeaponVisual/WeaponMax".visible=true
	
