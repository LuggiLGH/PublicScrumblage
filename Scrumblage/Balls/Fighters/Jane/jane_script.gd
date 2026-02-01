extends Node
@onready var jane_ball = $".."
@onready var meter_manager = $"../MeterManager"
@onready var hit_flipper = $"../Rotater/WeaponHolder/WeaponVisual/WeaponHitbox/HitFlipper"

@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponVisual/WeaponHitbox"

@onready var rotater = $"../Rotater"
@onready var sneaky = $"../Sneaky"


var stealthed=false
var stealthed_duration=0.0
var invisistab=0.0

func _ready():
	meter_manager.meter_full.connect(stealth_activate)
	EventManager._successfully_damaged_.connect(stab.unbind(2))
	meter_manager.meter_empty.connect(stealth_end)
	
	
func stealth_activate():
	if stealthed==false:
		stealthed_duration=0.0
		stealthed=true
		$"../HitProcessor".immune=true
		jane_ball.set_collision_layer_value(6,false)
		jane_ball.set_collision_layer_value(7,false)
		jane_ball.set_modulate(Color("ffffff70"))
		$"..".velocity=570
		hit_flipper.crit_chance=1.0
		sneaky.aggress=true
		sneaky.trigger_chance=0.35
		rotater.rotation_rate=5
		


func stealth_end():
	$"../HitProcessor".immune=false
	stealthed=false
	jane_ball.set_collision_layer_value(6,true)
	jane_ball.set_collision_layer_value(7,true)
	jane_ball.set_modulate(Color("ffffff"))
	$"..".velocity=400
	hit_flipper.crit_chance=0.0
	sneaky.aggress=false
	sneaky.trigger_chance=0.15
	rotater.rotation_rate=9
	

func _physics_process(delta):
	if stealthed:
		stealthed_duration+=delta
		#print(stealthed_duration)
		#print(0.15+0.02*stealthed_duration)
		meter_manager.lose_meter(0.175+0.025*stealthed_duration)
		

func stab(attacker):
	if attacker!=jane_ball:
		return
	meter_manager.gain_meter(35)
