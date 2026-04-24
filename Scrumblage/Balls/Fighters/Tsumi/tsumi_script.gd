extends BehaviourScript
@onready var meter_manager = $"../MeterManager"
@onready var rotater = $"../Rotater"
var active:bool=false
var spawn_pool = {
	#"Vee":preload("res://Balls/Fighters/Tsumi/clone_vee.tscn"),
	"Tablet":preload("res://Balls/Fighters/Tsumi/ball_tablet.tscn"),
	#"Mandalyn":preload("res://Balls/Fighters/Tsumi/clone_mandalyn.tscn"),
	"Hiro":preload("res://Balls/Fighters/Tsumi/clone_hiro.tscn"),
	#"Beta":preload("res://Balls/Fighters/Tsumi/clone_beta.tscn"),
}
##("res://Balls/Fighters/Tsumi/ball_mandalyn_clone.tscn"):{"SIZE":3,"CHANCE":20,"RES":preload("res://Balls/Fighters/Tsumi/ball_mandalyn_clone.tscn")},

var summon_cd=8
var timer=0.0
var count:float=1
var base_count:float=1
@onready var count_label = $"../StatsUI/BallStatDisplay/BattleBar/Icon/Count"
var my_stuff = {}
var stuff_time = {}

@onready var weapon: Sprite2D = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon"
@onready var weapon_spawn: Sprite2D = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/WeaponSpawn"


		
func _ready():
	super()
	
	ball.tree_exiting.connect(clear_summons)
	EventManager.critter.connect(crit)
	set_count(1)

func crit(critter):
	meter_manager.gain_meter(100)
		

func hit_process(data):
	var attacker = data.get("ATTACKER",null)
	var victim = data.get("VICTIM",null)
	var meter_gain=15
	if victim.is_in_group("AntiInteract"):
		return
		
	if attacker==ball:
		if victim.is_in_group("Main"):
			#if !active:
			#set_count(count+1)
			meter_manager.gain_meter(meter_gain)
		else:
			#set_count(count+1*Global.ALT_SCALE)
			meter_manager.gain_meter(meter_gain*Global.ALT_SCALE)
	return
	
func set_count(val):
	count=val
	var valer = count+5
	count_label.text="Sketch Rate: "+str(int(valer*10)/10.0)+"/s"
	
func _physics_process(delta):
	if !Global.can_act(ball) or ball.freezed:
		return
	#if active:
		#meter_manager.lose_meter(10*delta) 
		#if meter_manager.meter ==0:
			#clear_summons()
			#base_count+=1
			#set_count(base_count)
	else:
		
		set_count(count+15/100.0*delta)
		meter_manager.gain_meter((5+(count))*delta) 
	
	if meter_manager.is_full():
		summon_stuff()
	

	#timer+=delta
	#if timer>summon_cd:
		#summon_stuff()
		#timer=0.0
func clear_summons():
	for i in my_stuff.keys():
		if my_stuff.get(i,null)!=null:
			my_stuff[i].queue_free()
			my_stuff[i]=null
	#active=false
	
var spawn_value:float=0.0



func summon_stuff():
	sc.set_base_stat("Ball.velocity",75)
	sc.set_base_stat("Rotater.locked",true)
	meter_manager.clear_meter()
	weapon.visible=false
	weapon_spawn.visible=true
	SoundQueue.play("res://Sounds/pencil-writing-fx_B_minor.wav",1,1.5)
	await delay(1.2)
	sc.set_base_stat("Ball.velocity",600)
	sc.set_base_stat("Rotater.locked",false)
	weapon.visible=true
	weapon_spawn.visible=false
	#clear_summons()
	#if active==true:
		#return
		
	#set_count(count+4)
	#active=true
	#spawn_value=count
	if my_stuff.size()>=3:
		var oldest =""
		for i in stuff_time.keys():
			if oldest=="":
				oldest = i
			elif stuff_time[oldest]>stuff_time[i]:
				oldest=i
			
	
	summon_thing()
	
	#set_count(count+1)
		#if !Global.can_act(ball):
			
#
#func get_resource_rand():
	#var spawn_pool_copy=spawn_pool.duplicate(true)
	#for i in spawn_pool.keys():
		#if spawn_pool[i]["SIZE"]>spawn_value:
			#spawn_pool_copy.erase(i)
	#
	#for thing in my_stuff.keys():
		###If we have spawned something with the single flag
		#if spawn_pool[thing].get("SINGLE",false) and my_stuff[thing].size()>0:
			#for i in spawn_pool.keys():
				###Look for thing with that resource path
				#if thing==i:
					#spawn_pool_copy.erase(i)
					#break
	#
	#var total_chance:float=0.0
	#for i in spawn_pool_copy.values():
		#total_chance+=i["CHANCE"]
		#
	#var index = randf()*total_chance
	#for i in spawn_pool_copy.keys():
		#if index <=spawn_pool_copy[i]["CHANCE"]:
			#spawn_value-=spawn_pool_copy[i]["SIZE"]
			#return spawn_pool_copy[i]["RES"]
		#else:
			#index-=spawn_pool_copy[i]["CHANCE"]
func get_resource():
	var res
	var keys = spawn_pool.keys()
	##Commented out for repeats
	#for i in my_stuff.keys():
		#if my_stuff.get(i,null)!=null:
			#keys.erase(i)
			
	if keys.size()==0:
		return "NULL"
		
	return keys.pick_random()
	
	
func summon_thing():
	var key = get_resource()
	if key=="NULL":
		return
	var clone:BallBodyBase = spawn_thing(spawn_pool[key],false)
	clone.global_position=$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual".global_position
	
	var dir =Vector2.RIGHT.rotated(rotater.rotation)
	clone.global_position+=dir*55
	
	my_stuff[key]=(clone)
	stuff_time[key]=Time.get_ticks_msec()
	ball.get_parent().call_deferred("add_child",clone)
	
	clone.set_team(ball.team)
	clone.tree_exiting.connect(remove_stuff.bind(clone))
	clone.hitstop_effect(ball.freezed)
	await clone.ready
	
	clone.set_team(ball.team)
	clone.set_velocity(dir*clone.velocity)
	
	if key=="Tablet":
		clone.get_node("TabletScript").tsumi=self
	
	
func remove_stuff(thing):
	my_stuff.erase(thing)
	stuff_time.erase(thing)
	
