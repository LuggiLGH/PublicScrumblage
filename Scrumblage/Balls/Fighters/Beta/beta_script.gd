extends Node
@onready var beta_ball = $".."
@onready var meter_manager = $"../MeterManager"
@onready var rotater = $"../Rotater"
@onready var visuals = $"../Visuals"
@onready var aggressive = $"../Aggressive"
@onready var collision_shape_2d = $"../CollisionShape2D"
@onready var hit_processor = $"../HitProcessor"
@onready var hit_flipper = $"../Rotater/WeaponHolder2/WeaponHitbox/HitFlipper"


var active=false
func _ready():
	EventManager._successfully_damaged_.connect(meter_gain.unbind(2))
	beta_ball.bounce.connect(bounce)
	meter_manager.meter_full.connect(ability)

func meter_gain(attacker):
	if attacker==beta_ball and active==false:
		meter_manager.gain_meter(12.5-10*pow(scaler(),1.3))
		update_scale()
		
func bounce():
	if active==false:
		meter_manager.gain_meter(2.5-1.5*pow(scaler(),1.3))
		update_scale()
		
func update_scale():
	var scl=0.5
	rotater.scale=Vector2(1,1)*(1+0.4*scaler())
	visuals.scale=Vector2(1,1)*(1+scl*scaler())
	aggressive.effect_offset=80*(1+scl*scaler())
	collision_shape_2d.scale=Vector2(1,1)*(1+scl*scaler())
	hit_processor.damage_scale=1.0-0.8*scaler()
	hit_flipper.damage=4
	if active:
		hit_flipper.damage=8
		

func scaler():
	return (meter_manager.meter/100.0)

func ability():
	if active==false:
		active=true
		$"../ContactDamage".enabled=true
		rotater.cleave=true
		rotater.rotation_rate=8
		rotater.bounce_spin_boost=0.0
		beta_ball.velocity=550
		hit_flipper.crit_chance=0.15
		hit_flipper.self_knockback=0.0
		$"../Aggressive".trigger_chance=0.0
		$"../Rotater/WeaponHolder2/WeaponHitbox/ClashBouncer".disable=true
		
		
func ability_end():
	$"../ContactDamage".enabled=false
	hit_flipper.damage=3
	rotater.cleave=false
	rotater.rotation_rate=0.8
	rotater.bounce_spin_boost=6.0
	hit_flipper.crit_chance=0.05
	beta_ball.velocity=300
	hit_flipper.self_knockback=35.0
	active=false
	$"../Aggressive".trigger_chance=0.3
	$"../Rotater/WeaponHolder2/WeaponHitbox/ClashBouncer".disable=false


func _physics_process(delta):
	if active:
		meter_manager.lose_meter(0.185)
		update_scale()
		if meter_manager.meter==0.0:
			ability_end()
