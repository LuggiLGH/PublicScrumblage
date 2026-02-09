extends Node
@onready var ball=$".."
@onready var meter_manager = $"../MeterManager"
@onready var rotater = $"../Rotater"
var active:bool=false
var spawn_pool = {
	("res://Balls/Fighters/Tsumi/s_boot.tscn"):{"SIZE":1,"CHANCE":10,"RES":preload("res://Balls/Fighters/Tsumi/s_boot.tscn")},
	("res://Balls/Fighters/Tsumi/s_dworg.tscn"):{"SIZE":2,"CHANCE":15,"RES":preload("res://Balls/Fighters/Tsumi/s_dworg.tscn")},
	("res://Balls/Fighters/Tsumi/ball_tablet.tscn"):{"SINGLE":true,"SIZE":3,"CHANCE":50,"RES":preload("res://Balls/Fighters/Tsumi/ball_tablet.tscn")},
	
	("res://Balls/Fighters/Tsumi/ball_mandalyn_clone.tscn"):{"SIZE":3,"CHANCE":25,"RES":preload("res://Balls/Fighters/Tsumi/ball_mandalyn_clone.tscn")},
	
}

var summon_cd=8
var timer=0.0
var count:int=1
var base_count:int=1
@onready var count_label = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon/Node2D/Count"
var my_stuff = {}


		
func _ready():
	EventManager._successfully_damaged_.connect(hit_thing)
	meter_manager.meter_full.connect(summon_stuff)
	ball.tree_exiting.connect(clear_summons)
	EventManager.critter.connect(crit)

func crit(critter):
	if critter==ball:
		set_count(count+1)
		

func hit_thing(data):
	var attacker = data.get("ATTACKER",null)
	var victim = data.get("VICTIM",null)
	if attacker==ball:
		if victim.group=="Main":
			#if !active:
			set_count(count+1)
	return
	
func set_count(val):
	count=val
	count_label.text=str(count)
	
func _physics_process(delta):
	if !Global.can_act(ball) or ball.freezed:
		return
	if active:
		meter_manager.lose_meter(10*delta) 
		if meter_manager.meter ==0:
			clear_summons()
			#base_count+=1
			#set_count(base_count)
	else:
		meter_manager.gain_meter(8*delta) 
	
	

	#timer+=delta
	#if timer>summon_cd:
		#summon_stuff()
		#timer=0.0
func clear_summons():
	for i in my_stuff.keys():
		for x in my_stuff[i]:
			x.queue_free()
	active=false
	
var spawn_value:float=0.0
func summon_stuff():
	if active==true:
		return
	active=true
	spawn_value=count
	for i in range(count):
		
		if spawn_value<=0:
			return
		summon_thing()
		await STimer.delay(0.265)
		#if !Global.can_act(ball):
			

func get_resource_rand():
	var spawn_pool_copy=spawn_pool.duplicate(true)
	for i in spawn_pool.keys():
		if spawn_pool[i]["SIZE"]>spawn_value:
			spawn_pool_copy.erase(i)
	
	for thing in my_stuff.keys():
		##If we have spawned something with the single flag
		if spawn_pool[thing].get("SINGLE",false) and my_stuff[thing].size()>0:
			for i in spawn_pool.keys():
				##Look for thing with that resource path
				if thing==i:
					spawn_pool_copy.erase(i)
					break
	
	var total_chance:float=0.0
	for i in spawn_pool_copy.values():
		total_chance+=i["CHANCE"]
		
	var index = randf()*total_chance
	for i in spawn_pool_copy.keys():
		if index <=spawn_pool_copy[i]["CHANCE"]:
			spawn_value-=spawn_pool_copy[i]["SIZE"]
			return spawn_pool_copy[i]["RES"]
		else:
			index-=spawn_pool_copy[i]["CHANCE"]
	
	
	
func summon_thing():
	var resource = get_resource_rand()
	var clone:BallBodyBase = resource.instantiate()
	clone.global_position=$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual".global_position
	
	var dir =Vector2.RIGHT.rotated(rotater.rotation)
	clone.global_position+=dir*55
	
	if !my_stuff.keys().has(resource.resource_path):
		my_stuff[resource.resource_path]=[]
	my_stuff[resource.resource_path].append(clone)
	ball.get_parent().call_deferred("add_child",clone)
	
	clone.set_team(ball.team)
	clone.tree_exiting.connect(remove_stuff.bind(clone))
	clone.hitstop_effect(ball.freezed)
	await clone.ready
	
	clone.set_team(ball.team)
	clone.set_velocity(dir*clone.velocity)
	
func remove_stuff(thing):
	my_stuff[thing.scene_file_path].erase(thing)
