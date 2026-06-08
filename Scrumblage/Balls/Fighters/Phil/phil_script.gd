extends BehaviourScript
@onready var thinking = $"../Thinking"
@onready var think_icon = $"../Thinking/Icon"
@onready var meter_manager = $"../MeterManager"
signal pondering_icon
signal finished_pondering

var item_pool = [
	{"ID":"BOWLING","ICON":load("res://Balls/Fighters/Phil/bowling.png"),
	"RESOURCE":load("res://Balls/Fighters/Phil/ball_phil_bowling.tscn"),
	"STR":1},
	
	{"ID":"TRAFFIC","ICON":load("res://Balls/Fighters/Phil/traffic.png"),
	"RESOURCE":load("res://Balls/Fighters/Phil/ball_phil_cone.tscn"),
	"STR":1},
	
	{"ID":"BLEACH","ICON":load("res://Balls/Fighters/Phil/bleach.png"),
	"RESOURCE":load("res://Balls/Fighters/Phil/ball_phil_bleach.tscn"),
	"STR":1},
	
	{"ID":"SHIELD","ICON":load("res://Balls/Fighters/Phil/shield.png"),
	"STR":1}

]

var spawned_stuff=[]
var mirror_list=[]
var pool_position=0
@onready var shield_orbiter = $"../ShieldOrbiter"
var res_mirror = load("res://Balls/Fighters/Phil/ball_mirror.tscn")

var AND = load("res://Sounds/AND.wav")

func _ready():
	super()
	update_numbers()
	tree_exiting.connect(clear_stuff)
	if ball.skin=="Default":
		ball.data_transfer.connect(kiss_check)
	elif ball.skin == "Summer":
		$"../StatsUI/BallStatDisplay/Bowling".texture = load("res://Balls/Fighters/Phil/summerbowlingball.png")
		$"../StatsUI/BallStatDisplay/Bleach".texture = load("res://Balls/Fighters/Phil/summerdetergent.png")
		$"../StatsUI/BallStatDisplay/Shield".texture = load("res://Balls/Fighters/Phil/summershield.png")
		$"../StatsUI/BallStatDisplay/Traffic".texture = load("res://Balls/Fighters/Phil/summerroadcone.png")

func kiss_check(data):
	if data.get("ID","")=="KISSED":
		default.set_visual("Ugh")
		await HitstopManager.resume
		default.set_visual("Default")
		
func clear_stuff():
	for i in mirror_list:
		i.queue_free()
	for i in spawned_stuff:
		i.queue_free()

var health_inc = 3

func mirror_move():
	meter_manager.clear_meter()
	var clone:BallBodyBase = spawn_thing(res_mirror)
	pondering_icon.connect(clone.get_node("PhilMirrorScript").phil_is_thinking)
	finished_pondering.connect(clone.get_node("PhilMirrorScript").phil_is_done)
	clone.global_position=ball.global_position
	await get_tree().process_frame
	
	clone.get_node("HealthManager").set_max_health(health_inc)
	clone.get_node("HealthManager").update_health(health_inc)
	#health_inc+=1
	var rand_dir=Global.get_random_direction()
	clone.global_position+=rand_dir*35
	mirror_list.append(clone)
	clone.prefreeze_l_velocity=rand_dir
	clone.tree_exiting.connect(remove_mirror.bind(clone))
	clone.hitstop_effect(ball.freezed)
	#ball.get_parent().call_deferred("add_child",clone)
	#ball.get_parent().add_child(clone)
	clone.set_team(ball.team)
	
	await clone.ready
	clone.set_team(ball.team)
	clone.set_velocity(rand_dir*300)

func remove_mirror(mirr):
	mirror_list.erase(mirr)
	
	
	
func add_shield():
	var newshield=spawn_thing( load("res://Balls/Fighters/Phil/shield_orbiter.tscn"),false)
	
	newshield.get_node("WeaponHitbox").get_node("HitboxDamager").damage=item_pool[pool_position]["STR"]
	newshield.get_node("StrLabel").text=str(item_pool[pool_position]["STR"])
	
	newshield.set_team(ball.team)
	shield_orbiter.add_orbit_thing(newshield)
	item_pool[pool_position]["STR"]+=1
	update_numbers()
	

func mirror_shield():
	for i in mirror_list:
		var newshield= spawn_thing(load("res://Balls/Fighters/Phil/shield_orbiter.tscn"),false)
		newshield.set_team(ball.team)
		newshield.get_node("WeaponHitbox").get_node("HitboxDamager").damage=item_pool[pool_position]["STR"]
		newshield.get_node("StrLabel").text=str(item_pool[pool_position]["STR"])
	
		i.get_node("ShieldOrbiter").add_orbit_thing(newshield)
		
		item_pool[pool_position]["STR"]+=1
		update_numbers()

var counter=0.0
var ponder_counter=0.0
var pondering = false
@onready var default: Node2D = $"../Visuals/Default"

func think():
	sc.set_base_stat("Mood.disabled",true)
	default.set_visual("Pondering")
	thinking.visible=true
	think_icon.texture=item_pool[pool_position]["ICON"]

func done_think():
	sc.set_base_stat("Mood.disabled",false)
	pondering=false
	default.set_visual("Default")
	
	finished_pondering.emit()
	sc.set_base_stat("Mood.disabled",false)
	thinking.visible=false
	
	##Shield Move
	if item_pool[pool_position]["ID"]!="SHIELD":
		spawn_something(ball)
		
		item_pool[pool_position]["STR"]+=1
		await get_tree().physics_frame
		mirror_spawns()
		
	#elif item_pool[pool_position]["ID"]=="TRAFFIC":
		#var counter=0
		#var current_strength=item_pool[pool_position]["STR"]
		#while counter<current_strength:
			#counter+=1
			#spawn_something(ball)
		#item_pool[pool_position]["STR"]+=1
		#update_numbers()
		#
		#
		#for i in mirror_list:
			#current_strength=item_pool[pool_position]["STR"]
			#var count=0
			#while count<current_strength:
				#count+=1
				#spawn_something(i)
			#item_pool[pool_position]["STR"]+=1
		
			
	elif item_pool[pool_position]["ID"]=="SHIELD":
		add_shield()
		await get_tree().physics_frame
		mirror_shield()
		
	
	finished_pondering.emit()
	
var mirror_delay = 1.0
func _process(delta):
	if ball.freezed:
		return
	
	meter_manager.gain_meter(7*delta)
	if pondering:
		ponder_counter+=delta
		if ponder_counter>1.5:
			done_think()
			
		return
	
	counter+=delta
	if counter>3:
		counter=0.0
		ponder()
	
	
	if meter_manager.is_full():
		mirror_move()

func ponder():
	sc.set_base_stat("Mood.disabled",true)
	ponder_counter=0.0
	pondering=true
	
	pool_position=randi_range(0,3)
	#pool_position=1
	
	pondering_icon.emit(item_pool[pool_position]["ICON"])
	think()
	
	

func spawn_something(spawner):
	
	var clone:BallBodyBase = spawn_thing(item_pool[pool_position]["RESOURCE"])
	clone.global_position=spawner.global_position
	
	var rand_dir=Global.get_random_direction()

	clone.global_position+=rand_dir*135
	spawned_stuff.append(clone)
	clone.prefreeze_l_velocity=rand_dir
	clone.tree_exiting.connect(remove_stuff.bind(clone))
	clone.hitstop_effect(ball.freezed)
	#ball.get_parent().call_deferred("add_child",clone)
	#ball.get_parent().add_child(clone)
	
	match item_pool[pool_position]["ID"]:
		"BLEACH":
			clone.get_node("StrLabel").text=str(item_pool[pool_position]["STR"])
			clone.get_node("SCRIPT").str=item_pool[pool_position]["STR"]
		"TRAFFIC":
			
			clone.get_node("HealthManager").health=item_pool[pool_position]["STR"]
			clone.get_node("HealthManager").max_health=item_pool[pool_position]["STR"]
			clone.get_node("Visuals").get_node("HealthLabel").text=str(item_pool[pool_position]["STR"])
			clone.get_node("ContactDamager").contact_damage=item_pool[pool_position]["STR"]
			
		"BOWLING":
			clone.get_node("Visuals").get_node("StrLabel").text=str(item_pool[pool_position]["STR"])
			clone.get_node("ContactDamager").contact_damage=item_pool[pool_position]["STR"]
	
	
	clone.set_team(ball.team)
	await get_tree().physics_frame
	
	clone.set_team(ball.team)
	clone.set_velocity(rand_dir*650)
	

func mirror_spawns():
	if !is_instance_valid(ball):
		return
	for i in mirror_list:
		spawn_something(i)
		item_pool[pool_position]["STR"]+=1
	update_numbers()
		
	
func update_numbers():
	$"../StatsUI/BallStatDisplay/Bleach/Label".text=str(item_pool[2]["STR"])
	$"../StatsUI/BallStatDisplay/Traffic/Label".text=str(item_pool[1]["STR"])
	$"../StatsUI/BallStatDisplay/Bowling/Label".text=str(item_pool[0]["STR"])
	$"../StatsUI/BallStatDisplay/Shield/Label".text=str(item_pool[3]["STR"])


func remove_stuff(thing):
	spawned_stuff.erase(thing)

	
	
	
