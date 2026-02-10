extends Node
@onready var jane_ball = $".."
@onready var meter_manager = $"../MeterManager"
@onready var sneaky = $"../Sneaky"
var stat_controller:StatController

var stealthed=false
var stealthed_duration=0.0
var invisistab=0.0

func _ready():
	stat_controller=jane_ball.stat_controller
	meter_manager.meter_full.connect(stealth_activate)
	EventManager._successfully_damaged_.connect(stab)
	meter_manager.meter_empty.connect(stealth_end)
	
	
func stealth_activate():
	if stealthed==false:
		stealthed_duration=0.0
		stealthed=true
		stat_controller.set_base_stat("HitProcessor.immune",true)
		jane_ball.set_collision_layer_value(6,false)
		jane_ball.set_collision_layer_value(7,false)
		jane_ball.set_modulate(Color("ffffff70"))
		stat_controller.set_base_stat("Ball.velocity",600)
		stat_controller.set_base_stat("HitboxDamager.crit_chance",1.0)
		
		sneaky.aggress=true
		stat_controller.set_base_stat("Mood.trigger_chance",0.35)
		stat_controller.set_base_stat("Rotater.rotation_rate",5)
		


func stealth_end():
	stat_controller.set_base_stat("HitProcessor.immune",false)
	stealthed=false
	
	jane_ball.set_collision_layer_value(6,true)
	jane_ball.set_collision_layer_value(7,true)
	jane_ball.set_modulate(Color("ffffff"))
	stat_controller.set_base_stat("Ball.velocity",500)
	stat_controller.set_base_stat("HitboxDamager.crit_chance",0.0)
	
	sneaky.aggress=false
	stat_controller.set_base_stat("Mood.trigger_chance",0.15)
	stat_controller.set_base_stat("Rotater.rotation_rate",9)
	

func _physics_process(delta):
	if stealthed:
		stealthed_duration+=delta
		#print(stealthed_duration)
		#print(0.15+0.02*stealthed_duration)
		meter_manager.lose_meter(0.175+0.025*stealthed_duration)
	else:
		meter_manager.gain_meter(2*delta) 

func stab(data):
	var attacker=data["ATTACKER"]
	var victim=data["VICTIM"]
	if attacker!=jane_ball:
		return
	if victim.group!="Main":
		return
	meter_manager.gain_meter(30)
