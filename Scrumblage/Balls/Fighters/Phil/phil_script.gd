extends BehaviourScript
@onready var thinking = $"../Thinking"
@onready var think_icon = $"../Thinking/Icon"
@onready var meter_manager = $"../MeterManager"
signal pondering_icon
signal finished_pondering

var item_pool = [
	{"ID":"BOWLING","ICON":load("res://Balls/Fighters/Phil/bowling.png"),
	"RESOURCE":load("res://Balls/Fighters/Phil/ball_phil_bowling.tscn"),
	"STR":0},
	
	{"ID":"TRAFFIC","ICON":load("res://Balls/Fighters/Phil/traffic.png"),
	"RESOURCE":load("res://Balls/Fighters/Phil/ball_phil_cone.tscn"),
	"STR":0},
	
	{"ID":"BLEACH","ICON":load("res://Balls/Fighters/Phil/bleach.png"),
	"RESOURCE":load("res://Balls/Fighters/Phil/ball_phil_bleach.tscn"),
	"STR":0},
	
	{"ID":"SHIELD","ICON":load("res://Balls/Fighters/Phil/shield.png"),
	"STR":0}
	
]

var spawned_stuff=[]
var mirror_list=[]
var pool_position=0
@onready var shield_orbiter = $"../ShieldOrbiter"
var res_mirror = load("res://Balls/Fighters/Phil/ball_mirror.tscn")

func _ready():
	super()
	EventManager._successfully_damaged_.connect(hit_success)
	meter_manager.meter_full.connect(mirror_move)
	tree_exiting.connect(clear_stuff)

func clear_stuff():
	for i in mirror_list:
		i.queue_free()
	for i in spawned_stuff:
		i.queue_free()

func mirror_move():
	meter_manager.clear_meter()
	var clone:BallBodyBase = res_mirror.instantiate()
	pondering_icon.connect(clone.get_node("PhilMirrorScript").phil_is_thinking)
	finished_pondering.connect(clone.get_node("PhilMirrorScript").phil_is_done)
	clone.global_position=ball.global_position
	
	var rand_dir=Global.get_random_direction()
	clone.global_position+=rand_dir*35
	mirror_list.append(clone)
	clone.prefreeze_l_velocity=rand_dir
	clone.tree_exiting.connect(remove_mirror.bind(clone))
	clone.hitstop_effect(ball.freezed)
	ball.get_parent().call_deferred("add_child",clone)
	#ball.get_parent().add_child(clone)
	clone.set_team(ball.team)
	
	await clone.ready
	clone.set_team(ball.team)
	clone.set_velocity(rand_dir*300)

func remove_mirror(mirr):
	mirror_list.erase(mirr)
	
	
func hit_success(data):
	var attacker = data["ATTACKER"]
	var victim = data["VICTIM"]
	var meter_gain=10
	if victim.is_in_group("AntiInteract"):
		return
	if attacker==ball:
		if victim.is_in_group("Main"):
			meter_manager.gain_meter(meter_gain)
		else:
			meter_manager.gain_meter(meter_gain*Global.ALT_SCALE)
	
func add_shield():
	item_pool[pool_position]["STR"]+=1
	var newshield= load("res://Balls/Fighters/Phil/shield_orbiter.tscn").instantiate()
	
	newshield.get_node("WeaponHitbox").get_node("HitboxDamager").damage=item_pool[pool_position]["STR"]
	newshield.get_node("StrLabel").text=str(item_pool[pool_position]["STR"])
	update_numbers()
	newshield.set_team(ball.team)
	shield_orbiter.add_orbit_thing(newshield)
	await newshield.ready
	newshield.set_team(ball.team)
	
func mirror_shield():
	for i in mirror_list:
		item_pool[pool_position]["STR"]+=1
		var newshield= load("res://Balls/Fighters/Phil/shield_orbiter.tscn").instantiate()
		newshield.set_team(ball.team)
		newshield.get_node("WeaponHitbox").get_node("HitboxDamager").damage=item_pool[pool_position]["STR"]
		newshield.get_node("StrLabel").text=str(item_pool[pool_position]["STR"])
		update_numbers()
		i.get_node("ShieldOrbiter").add_orbit_thing(newshield)

var counter=0.0
var ponder_counter=0.0
var pondering = false

func think():
	sc.set_base_stat("Mood.disabled",true)
	think_sprite.visible=true
	thinking.visible=true
	think_icon.texture=item_pool[pool_position]["ICON"]
@onready var think_sprite = $"../Visuals/Pondering"

func done_think():
	sc.set_base_stat("Mood.disabled",false)
	pondering=false
	think_sprite.visible=false
	
	finished_pondering.emit()
	sc.set_base_stat("Mood.trigger_chance",0.2)
	thinking.visible=false
	
	##Shield Move
	if item_pool[pool_position]["ID"]!="SHIELD":
		spawn_thing(ball)
		await get_tree().physics_frame
		mirror_spawns()
		finished_pondering.emit()
	elif pool_position==3:
		add_shield()
		await get_tree().physics_frame
		mirror_shield()
		finished_pondering.emit()
	
var mirror_delay = 1.0
func _process(delta):
	if ball.freezed:
		return
	
	meter_manager.gain_meter(6*delta) 
	
	if pondering:
		ponder_counter+=delta
		if ponder_counter>1.5:
			done_think()
			
		return
	
	counter+=delta
	if counter>3.25:
		counter=0.0
		ponder()
	

func ponder():
	sc.set_base_stat("Mood.trigger_chance",0.0)
	ponder_counter=0.0
	pondering=true
	
	pool_position=randi_range(0,3)
	#pool_position=3
	
	pondering_icon.emit(item_pool[pool_position]["ICON"])
	think()
	
	

func spawn_thing(spawner):
	
	item_pool[pool_position]["STR"]+=1
	var clone:BallBodyBase = item_pool[pool_position]["RESOURCE"].instantiate()
	clone.global_position=spawner.global_position
	
	var rand_dir=Global.get_random_direction()

	clone.global_position+=rand_dir*35
	spawned_stuff.append(clone)
	clone.prefreeze_l_velocity=rand_dir
	clone.tree_exiting.connect(remove_stuff.bind(clone))
	clone.hitstop_effect(ball.freezed)
	#ball.get_parent().call_deferred("add_child",clone)
	ball.get_parent().add_child(clone)
	
	match item_pool[pool_position]["ID"]:
		"BLEACH":
			clone.get_node("StrLabel").text=str(item_pool[pool_position]["STR"])
			clone.get_node("SCRIPT").str=item_pool[pool_position]["STR"]
		"TRAFFIC":
			clone.get_node("HealthManager").health=item_pool[pool_position]["STR"]
			clone.get_node("HealthManager").max_health=item_pool[pool_position]["STR"]
			clone.get_node("Visuals").get_node("HealthLabel").text=str(item_pool[pool_position]["STR"])
			#clone.get_node("ContactDamager").contact_damage=item_pool[pool_position]["STR"]
		"BOWLING":
			clone.get_node("StrLabel").text=str(item_pool[pool_position]["STR"])
			clone.get_node("ContactDamager").contact_damage=item_pool[pool_position]["STR"]
	update_numbers()
	
	clone.set_team(ball.team)
	await get_tree().physics_frame
	
	clone.set_team(ball.team)
	clone.set_velocity(rand_dir*650)
	
	
	

func mirror_spawns():
	if !is_instance_valid(ball):
		return
	for i in mirror_list:
		spawn_thing(i)
		
	
func update_numbers():
	$"../StatsUI/BallStatDisplay/Bleach/Label".text=str(item_pool[2]["STR"])
	$"../StatsUI/BallStatDisplay/Traffic/Label".text=str(item_pool[1]["STR"])
	$"../StatsUI/BallStatDisplay/Bowling/Label".text=str(item_pool[0]["STR"])
	$"../StatsUI/BallStatDisplay/Shield/Label".text=str(item_pool[3]["STR"])


func remove_stuff(thing):
	spawned_stuff.erase(thing)

	
	
	
