extends Node
@onready var beta_ball = $".."
@onready var meter_manager = $"../MeterManager"
@onready var aggressive = $"../Aggressive"

var stat_controller:StatController

var active=false
func _ready():
	stat_controller=beta_ball.stat_controller
	EventManager._successfully_damaged_.connect(meter_gain)
	beta_ball.bounce.connect(bounce)
	meter_manager.meter_full.connect(ability)

func meter_gain(data):
	
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==beta_ball and active==false:
		if victim.group!="Main":
			return
		meter_manager.gain_meter(12-9*pow(scaler(),1.3))
		update_scale()
		
func bounce():
	if active==false:
		meter_manager.gain_meter(4-3.5*pow(scaler(),1))
		update_scale()
		
func update_scale():
	var scl=0.5
	stat_controller.set_base_stat("Rotater.scale",Vector2(1,1)*(1+0.4*scaler()))
	stat_controller.set_base_stat("Visuals.scale",Vector2(1,1)*(1+scl*scaler()))
	aggressive.effect_offset=80*(1+scl*scaler())
	stat_controller.set_base_stat("Ball.collision_scale",Vector2(1,1)*(1+scl*scaler()))
	stat_controller.set_base_stat("HitProcessor.damage_scale",1.0-0.8*scaler())

	if active:
		stat_controller.set_base_stat("HitboxDamager.damage",8)
	else:
		
		stat_controller.set_base_stat("HitboxDamager.damage",4)
		

func scaler():
	return (meter_manager.meter/100.0)

func ability():
	if active==false:
		active=true
		stat_controller.set_base_stat("ContactDamage.enabled",true)
		
		stat_controller.set_base_stat("Rotater.cleave",true)
		stat_controller.set_base_stat("Rotater.rotation_rate",10)
		stat_controller.set_base_stat("Rotater.bounce_spin_boost",0.0)
		stat_controller.set_base_stat("Ball.velocity",550)
		stat_controller.set_base_stat("HitboxDamager.crit_chance",0.25)
		stat_controller.set_base_stat("Ball.self_knockback",0.0)
		stat_controller.set_base_stat("HitboxDamager.knockback",10.0)
		stat_controller.set_base_stat("HitboxDamager.self_knockback",10.0)
		
		stat_controller.set_base_stat("Mood.trigger_chance",0.0)
		stat_controller.set_base_stat("ClashBouncer.disable",true)
		
		
func ability_end():
	stat_controller.set_base_stat("ContactDamage.enabled",false)
	stat_controller.set_base_stat("Rotater.cleave",true)
	stat_controller.set_base_stat("Rotater.rotation_rate",0.8)
	stat_controller.set_base_stat("Rotater.bounce_spin_boost",6.0)
	stat_controller.set_base_stat("HitboxDamager.crit_chance",0.05)
	stat_controller.set_base_stat("Ball.velocity",300)
	stat_controller.set_base_stat("Ball.self_knockback",35.0)
	stat_controller.set_base_stat("HitboxDamager.knockback",70.0)
	stat_controller.set_base_stat("HitboxDamager.self_knockback",35.0)
	active=false
	
	stat_controller.set_base_stat("Mood.trigger_chance",0.3)
	stat_controller.set_base_stat("ClashBouncer.disable",false)


func _physics_process(delta):
	if active and !beta_ball.freezed:
		meter_manager.lose_meter(0.165)
		update_scale()
		if meter_manager.meter==0.0:
			ability_end()
