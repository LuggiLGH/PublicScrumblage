extends BehaviourScript
@onready var ball = $".."
@onready var meter_manager = $"../MeterManager"
@onready var aggressive = $"../Aggressive"


var active=false
func _ready():
	super()
	sc=ball.stat_controller
	EventManager._successfully_damaged_.connect(meter_gain)
	ball.bounce.connect(bounce)
	meter_manager.meter_full.connect(ability)

func meter_gain(data):
	
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==ball and active==false:
		if victim.group!="Main":
			return
		#meter_manager.gain_meter(12-9*pow(scaler(),1.3))
		update_scale()
		
func bounce():
	if active==false:
		meter_manager.gain_meter(2.2)
		update_scale()
		
func update_scale():
	var scl=0.5
	sc.set_base_stat("Rotater.scale",Vector2(1,1)*(1+0.4*scaler()))
	sc.set_base_stat("Visuals.scale",Vector2(1,1)*(1+scl*scaler()))
	aggressive.effect_offset=80*(1+scl*scaler())
	sc.set_base_stat("Ball.collision_scale",Vector2(1,1)*(1+scl*scaler()))
	sc.set_base_stat("HitProcessor.damage_scale",1.0-0.8*scaler())

	if active:
		sc.set_base_stat("HitboxDamager.damage",8)
	else:
		
		sc.set_base_stat("HitboxDamager.damage",4)
		

func scaler():
	return (meter_manager.meter/100.0)

func ability():
	if active==false:
		active=true
		sc.set_base_stat("ContactDamage.enabled",true)
		
		sc.set_base_stat("Rotater.cleave",true)
		sc.set_base_stat("Rotater.rotation_rate",10)
		sc.set_base_stat("Rotater.bounce_spin_boost",0.0)
		sc.set_base_stat("Ball.velocity",550)
		sc.set_base_stat("HitboxDamager.crit_chance",0.25)
		sc.set_base_stat("Ball.self_knockback",0.0)
		sc.set_base_stat("HitboxDamager.knockback",10.0)
		sc.set_base_stat("HitboxDamager.self_knockback",0.0)
		
		sc.set_base_stat("Mood.trigger_chance",0.0)
		sc.set_base_stat("ClashBouncer.disable",true)
		
		
func ability_end():
	sc.set_base_stat("ContactDamage.enabled",false)
	sc.set_base_stat("Rotater.cleave",true)
	sc.set_base_stat("Rotater.rotation_rate",0.8)
	sc.set_base_stat("Rotater.bounce_spin_boost",6.0)
	sc.set_base_stat("HitboxDamager.crit_chance",0.05)
	sc.set_base_stat("Ball.velocity",300)
	sc.set_base_stat("Ball.self_knockback",35.0)
	sc.set_base_stat("HitboxDamager.knockback",70.0)
	sc.set_base_stat("HitboxDamager.self_knockback",35.0)
	active=false
	
	sc.set_base_stat("Mood.trigger_chance",0.3)
	sc.set_base_stat("ClashBouncer.disable",false)


func _physics_process(delta):
	if active and !ball.freezed:
		meter_manager.lose_meter(0.185)
		update_scale()
		if meter_manager.meter==0.0:
			ability_end()
