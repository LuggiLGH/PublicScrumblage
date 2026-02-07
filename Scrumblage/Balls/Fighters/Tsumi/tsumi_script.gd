extends Node
@onready var ball=$".."
@onready var meter_manager = $"../MeterManager"
@onready var rotater = $"../Rotater"
var active:bool=false
var spawn_pool = [
	{"CHANCE":10,"RES":preload("res://Balls/Fighters/Tsumi/s_boot.tscn")}
]

var total_chance:float=0.0
var summon_cd=8
var timer=0.0
var count:int=1
@onready var count_label = $"../Rotater/WeaponHolder/WeaponHitbox/WeaponVisual/Weapon/Node2D/Count"
var my_stuff = []


func _init():
	for i in spawn_pool:
		total_chance+=i["CHANCE"]
		
func _ready():
	EventManager._successfully_damaged_.connect(hit_thing)
	meter_manager.meter_full.connect(summon_stuff)
	
func hit_thing(data):
	var attacker = data.get("ATTACKER",null)
	var victim = data.get("VICTIM",null)
	if attacker==ball:
		if victim.group=="Main" and !active:
			meter_manager.gain_meter(20)
	return
	
func set_count(val):
	count=val
	count_label.text=str(count)
	
func _physics_process(delta):
	if !Global.can_act(ball) or ball.freezed:
		return
	if active:
		meter_manager.lose_meter(12.5*delta) 
		if meter_manager.meter ==0:
			clear_summons()
			set_count(count+1)
	else:
		meter_manager.gain_meter(6.5*delta) 
	
	#timer+=delta
	#if timer>summon_cd:
		#summon_stuff()
		#timer=0.0
func clear_summons():
	for i in my_stuff:
		i.queue_free()
	active=false
	
func summon_stuff():
	if active==true:
		return
	active=true
	for i in range(count):
		summon_thing()
		await STimer.delay(0.35)
		#if !Global.can_act(ball):
			

func get_resource_rand():
	var index = randf()*total_chance
	for i in spawn_pool:
		if index <=i["CHANCE"]:
			return i["RES"]
		else:
			index-=i["CHANCE"]
	
	
	
func summon_thing():
	var resource = get_resource_rand()
	var clone:BallBodyBase = resource.instantiate()
	clone.global_position=$"../Rotater/WeaponHolder/WeaponHitbox/WeaponVisual".global_position
	
	var dir =Vector2.RIGHT.rotated(rotater.rotation)
	clone.global_position+=dir*55
	
	my_stuff.append(clone)
	clone.set_team(ball.team)
	clone.tree_exiting.connect(remove_stuff.bind(clone))
	clone.hitstop_effect(ball.freezed)
	ball.get_parent().call_deferred("add_child",clone)
	await clone.ready
	clone.set_velocity(dir*clone.velocity)
	
func remove_stuff(thing):
	my_stuff.erase(thing)
