extends BehaviourScript
@onready var meter_manager = $"../MeterManager"
signal pondering_icon
signal finished_pondering

var counter=0.0
var f_orbit_res = load("res://Balls/Fighters/Sable/fireball_orbiter.tscn")
const BALL_SOUL_SABLE = preload("uid://byor330rdon2a")


var spawned_stuff=[]
var pool_position=0
@onready var fireball_orbiter = $"../FireballOrbiter"
var rotation_speed
var radius

var trigger_spin_speed:float=7
var sping_dur:float=1.42
var fireball_cd=3.5
var r_plus:float = 135

var souls = {}

func _ready():
	super()
	EventManager._successfully_damaged_.connect(hit_success)
	tree_exiting.connect(clear_stuff)
	rotation_speed=fireball_orbiter.rotation_speed
	sping_dur = (trigger_spin_speed-rotation_speed)/sping_dur
	radius = fireball_orbiter.orbit_radius
	meter_manager.meter_full.connect(ability)
	
	EventManager.status_effected.connect(status_manage)
	
func status_manage(data):
	var victim = data["VICTIM"]
	var type = data["EFFECT"]
	if !ball==victim:
		return
	if  type == "PETRIFY" or type == "SPOOKED":
		clear_stuff()
	

func clear_stuff():
	for i in spawned_stuff:
		i.queue_free()

func hit_success(data):
	var attacker = data["ATTACKER"]
	var victim = data["VICTIM"]
	var flame_meter_gain = 2.5
	var type = data["TYPE"]
	if victim.is_in_group("AntiInteract"):
		return
	if spawned_stuff.has(attacker) :
		if !victim.is_in_group("Soul"):
			StatusEffectManager.set_effect(victim,"BURNING",1)
			
		if !victim.is_in_group("Soul"):
			if victim.is_in_group("Main"):
				meter_manager.gain_meter(flame_meter_gain)
			else:
				meter_manager.gain_meter(flame_meter_gain*Global.ALT_SCALE)
				
	elif attacker==ball and fireball_orbiter.rotation_speed<=rotation_speed:
		fireball_orbiter.rotation_speed*=-1.0
		await get_tree().process_frame
		spin_trigger()
	elif victim==ball:
		if !type=="STATUS_EFFECT" and fireball_orbiter.rotation_speed<=rotation_speed:
			remove_fireball()
			counter=0.0
			spin_trigger()
		
		
func ability():
	meter_manager.clear_meter()
	for victim in get_tree().get_nodes_in_group("Main"):
		if victim.team==ball.team:
			continue
		var status = StatusEffectManager.set_effect(victim,"PETRIFY",5.65)
		var sc:StatController = victim.stat_controller
		var dir =Global.get_random_direction()
		var newb = BALL_SOUL_SABLE.instantiate()
		newb.get_node("SoulScript").linked_target=victim
		var save_health = victim.stat_controller.get_stat("HealthManager.health")
		await get_tree().physics_frame
		ball.get_parent().add_child(newb)
		newb.set_team(victim.team)
		newb.set_velocity(dir*1050)
		newb.global_position=victim.global_position
		
		StatusEffectManager.set_effect(newb,"SPOOKED",999)
		var b_sc:StatController = newb.stat_controller
	
		b_sc.set_base_stat("HealthManager.health",save_health)
		
		if !status.is_connected("tree_exiting",queue_soul):
			status.tree_exiting.connect(queue_soul.bind(newb))
		if !newb.is_connected("tree_exiting",remove_soul):
			newb.tree_exiting.connect(remove_soul.bind(newb))
		if !victim.is_connected("tree_exiting",queue_soul):
			victim.tree_exiting.connect(queue_soul.bind(newb))
		souls[newb] = victim
		update_aggre()
	
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
	ball.set_velocity(dir*(ball.get_velocity().length()))
		
func update_aggre():
	sneaky.aggress=souls.size()>0
	if souls.size()>0:
		sc.set_base_stat("Mood.trigger_chance",0.35)
	else:
		sc.set_base_stat("Mood.trigger_chance",0.15)
	
func queue_soul(s):
	if is_instance_valid(s):
		s.queue_free()
	
func remove_soul(s):
	souls.erase(s)
	update_aggre()

@onready var sneaky = $"../Sneaky"

func spin_trigger():
	fireball_orbiter.rotation_speed=trigger_spin_speed
	for i:BallBodyBase in spawned_stuff:
		set_fireball(i,true)

func set_fireball(thing,truefalse:bool):
	thing.stat_controller.set_base_stat("Hitbox.collision_disabled",!truefalse)
	if truefalse:
		thing.modulate=Color(1.0, 1.0, 1.0, 1)
	else:
		thing.modulate=Color(1.0, 1.0, 1.0, 0.361)
	

func remove_fireball():
	if spawned_stuff.size()>0:
		spawned_stuff.front().queue_free()
	fireball_orbiter.update_spacing()

func add_fireball():
	var newshield= f_orbit_res.instantiate()
	newshield.set_team(ball.team)

	fireball_orbiter.add_orbit_thing(newshield)
	
	spawned_stuff.append(newshield)
	newshield.tree_exiting.connect(remove_stuff.bind(newshield))
	if fireball_orbiter.rotation_speed>rotation_speed:
		set_fireball(newshield,true)
	else:
		
		set_fireball(newshield,false)

	
func _process(delta):
	if ball.freezed:
		return
	
	counter+=delta
	#return
	if counter>fireball_cd and spawned_stuff.size()<4:
		counter=0.0
		add_fireball()
	
	if souls.size()==0:	
		meter_manager.gain_meter(4.5*delta)
	
	if fireball_orbiter.rotation_speed>rotation_speed:
		fireball_orbiter.rotation_speed=max(rotation_speed,fireball_orbiter.rotation_speed-sping_dur*delta)
		fireball_orbiter.change_radius(radius+r_plus*pow((fireball_orbiter.rotation_speed-rotation_speed)/(trigger_spin_speed-rotation_speed),0.5))
		if fireball_orbiter.rotation_speed==rotation_speed:
			for i in spawned_stuff:
				set_fireball(i,false)
		

func remove_stuff(thing):
	spawned_stuff.erase(thing)

	
	
	
