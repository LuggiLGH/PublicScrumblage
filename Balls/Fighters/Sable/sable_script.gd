extends BehaviourScript
@onready var meter_manager = $"../MeterManager"

var counter=0.0
var f_orbit_res = load("res://Balls/Fighters/Sable/fireball_orbiter.tscn")
const BALL_SOUL_SABLE = preload("uid://byor330rdon2a")


var pool_position=0
@onready var fireball_orbiter = $"../FireballOrbiter"
var rotation_speed
var radius

var trigger_spin_speed:float=12
var sping_dur:float=0.65
var fireball_cd:float=2.5
var r_plus:float = 175
var max_f_ball=5
var souls = {}
var deactivate_rot = 5

func _ready():
	super()
	rotation_speed=fireball_orbiter.rotation_speed
	radius = fireball_orbiter.orbit_radius

	
	EventManager.status_effected.connect(status_manage)
	
func status_manage(data):
	var victim = data["VICTIM"]
	var type = data["EFFECT"]
	if !ball==victim:
		return
	if  type==("PETRIFY") or type==("SPOOKED"):
		clear_list()
	
var attacked=false
var was_attacked=false

func hit_process(data):
	var attacker = data["ATTACKER"]
	var victim = data["VICTIM"]
	var flame_meter_gain = 2.5
	var type = data["TYPE"]
	var dmg = data["DAMAGE"]
	var id = data["ID"]
	if victim.is_in_group("AntiInteract"):
		return
	if spawn_list.has(attacker) :
		if !victim.is_in_group("Soul"):
			StatusEffectManager.set_effect(ball,victim,"BURNING",1,{"SOURCE":ball})
			
		if !victim.is_in_group("Soul"):
			meter_manager.gain_meter(flame_meter_gain*victim.get_value_scale())
				
	elif attacker==ball:
		if id=="Melee":
			fireball_orbiter.rotation_speed*=-1.0
			spin_trigger()
	#elif victim==ball:
		#for i in range(dmg):
			#remove_fireball()
		
		
func ability():
	meter_manager.clear_meter()
	for victim in get_tree().get_nodes_in_group("Main"):
		if victim.team==ball.team:
			continue
		var status = StatusEffectManager.set_effect(ball,victim,"PETRIFY",5.65)
		var sc:StatController = victim.stat_controller
		var dir =Global.get_random_direction()
		var newb = spawn_thing(BALL_SOUL_SABLE,false)
		newb.velocity = victim.velocity
		newb.get_node("HealthManager").max_health = victim.stat_controller.get_stat("HealthManager.health")
		ball.get_parent().add_child(newb)
		newb.get_node("SoulScript").linked_target=victim
		newb.global_position = victim.global_position
		var save_health = victim.stat_controller.get_stat("HealthManager.health")
		newb.set_team(victim.team)
		newb.set_velocity(dir*1050)
		
		StatusEffectManager.set_effect(ball,newb,"SPOOKED",999)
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
	if souls.size()>0:
		sc.set_base_stat("Mood.trigger_chance",0.35)
	else:
		sc.set_base_stat("Mood.trigger_chance",0.2)
	
func queue_soul(s):
	if is_instance_valid(s):
		s.queue_free()
	
func remove_soul(s):
	souls.erase(s)
	update_aggre()


func spin_trigger():
	fireball_orbiter.rotation_speed=trigger_spin_speed
	for i:BallBodyBase in spawn_list:
		set_fireball(i,true)

func set_fireball(thing,truefalse:bool):
	if souls.has(thing):
		return
	thing.stat_controller.set_base_stat("HitProcessor.immune",truefalse)
	thing.stat_controller.set_base_stat("Hitbox.active",truefalse)
	if truefalse:
		thing.modulate=Color(1.0, 1.0, 1.0, 1)
	else:
		thing.modulate=Color(1.0, 1.0, 1.0, 0.361)
	


func add_fireball():
	var newshield= spawn_thing(f_orbit_res,false)
	await get_tree().process_frame
	fireball_orbiter.add_orbit_thing(newshield)
	if fireball_orbiter.rotation_speed>rotation_speed:
		set_fireball(newshield,true)
	else:
		set_fireball(newshield,false)

	
func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	counter+=delta
	#return
	if counter>fireball_cd and spawn_list.size()<max_f_ball:
		counter=0.0
		add_fireball()
	
	if souls.size()==0:	
		meter_manager.gain_meter(4.5*delta)
	if fireball_orbiter.rotation_speed>rotation_speed:
		fireball_orbiter.rotation_speed=lerpf(fireball_orbiter.rotation_speed,rotation_speed,sping_dur*delta)
		var ratio = (fireball_orbiter.rotation_speed - rotation_speed) / (trigger_spin_speed - rotation_speed)
		fireball_orbiter.orbit_radius=lerpf(fireball_orbiter.orbit_radius,radius + r_plus * pow(ratio, 1.5),delta*5)
	if fireball_orbiter.rotation_speed<=deactivate_rot:
		for i in spawn_list:
			set_fireball(i,false)

	
	
	if meter_manager.is_full():
		ability()

	
	
	
