extends BehaviourScript
@onready var rotater = $"../Rotater"
@onready var rotater_2 = $"../Rotater2"
@onready var rotater_3 = $"../Rotater3"

@onready var looper = $Looper
@onready var orwyn_clap = $"../OrwynClap"

@onready var weapon_holder = $"../Rotater/WeaponHolder"
@onready var weapon_holder2 = $"../Rotater2/WeaponHolder"

const OMM = preload("uid://dk4im1epj7fbe")
const ORWYN_FLAME = preload("uid://bsx46sbbevchd")
const ORWYN_ROCKET = preload("uid://c0vrule7k3j37")
const SWORD_ORBITER = preload("uid://cxikwnmmxv83v")
const BLACK_HOLE = preload("uid://b0doarpa4u1jf")


@onready var rocket_marker = $"../Rotater3/WeaponHolder/Marker2D"
@onready var rocket_launcher = $"../Rotater3/WeaponHolder/RocketLauncher"
@onready var rocket_launcher_2 = $"../Rotater3/WeaponHolder/RocketLauncher2"

var meter_rate=2
var addition_rate_max=5
@onready var sword_orbiter = $"../SwordOrbiter"


var spells = {
	##MAGIC MISSILES
	1:{"COST":0,
	"CALLABLE":magic_missile_small,
	"SEQUENCE":["3"]},
	#
	###MAGIC MISSILES STRONG
	#2:{"COST":40,
	#"CALLABLE":magic_missile_big,
	#"SEQUENCE":["3","3","3"]},
	
	##Flamethrower
	3:{"COST":30,
	"CALLABLE":flamethrower,
	"SEQUENCE":["1","1","1"]},
	
	##Rocket Shoot
	4:{"COST":35,
	"CALLABLE":rocket,
	"SEQUENCE":["2","2","2"]},
	#
	###Bubble
	#5:{"COST":20,
	#"CALLABLE":bubble,
	#"SEQUENCE":["3","3"]},
	#
	###FREEZE
	6:{"COST":70,
	"CALLABLE":snowgrave,
	"SEQUENCE":["5","4","1","5","2","2","5","1","5"]},
	##
	####Sword small
	7:{"COST":10,
	"CALLABLE":energy_sword,
	"SEQUENCE":["4"]},
	#
	####Sword big
	#8:{"COST":30,
	#"CALLABLE":energy_sword_big,
	#"SEQUENCE":["4"]},
	
	9:{"COST":50,
	"CALLABLE":black_hole_spell,
	"SEQUENCE":["2","2","5","5","2","5"]},
	
}
@onready var meter_manager = $"../MeterManager"
var casting=false
var spelling=false

func _ready():
	super()
	looper.trigger.connect(random_cast)

	spells.get(1)

func energy_sword():
	var newSword=spawn_thing(SWORD_ORBITER,false)
	sword_orbiter.add_orbit_thing(newSword)


func energy_sword_big():
	var newSword=spawn_thing(SWORD_ORBITER,false)
	sword_orbiter.add_orbit_thing(newSword)
	var newSword2=spawn_thing(SWORD_ORBITER,false)
	sword_orbiter.add_orbit_thing(newSword2)
	var newSword3=spawn_thing(SWORD_ORBITER,false)
	sword_orbiter.add_orbit_thing(newSword3)


func bubble():
	health_manager.add_overhealth(20)

func rocket():
	
	sc.add_modifier("Ball.velocity",1,0.3,"ORW_ROCKET")
	spelling=true
	rotater.visible=false
	rotater_2.visible=false
	rotater_3.visible=true
	rocket_launcher.visible=true
	rocket_launcher_2.visible=false
	
	await delay(3)
	rocket_launcher.visible=false
	rocket_launcher_2.visible=true
	sc.remove_modifier("ORW_ROCKET")
	var new_missile = spawn_thing(ORWYN_ROCKET)
	new_missile.set_velocity(900*Vector2.RIGHT.rotated(rotater_3.global_rotation))
	new_missile.global_position=$"../Rotater3/WeaponHolder/Marker2D".global_position
	ball.add_velocity(600*-Vector2.RIGHT.rotated(rotater_3.global_rotation))
	
	await delay(0.5)
	rotater.visible=true
	rotater_2.visible=true
	rotater_3.visible=false
	
	spelling=false
	
func flamethrower():
	spelling=true
	flame_loop()
	sc.add_modifier("Rotater.rotation_rate",1,2,"ORW_FLAMETHROWER")
	sc.add_modifier("Rotater.bounce_spin_boost",1,0.2,"ORW_FLAMETHROWER")
	#sc.add_modifier("Ball.velocity",1,0.3,"ORW_FLAMETHROWER")
	await delay(3)
	spelling=false
	sc.remove_modifier("ORW_FLAMETHROWER")

func flame_loop():
	while spelling==true:
		var initial_velocity=900
		var new_missile = spawn_thing(ORWYN_FLAME)
		
		var holder=weapon_holder
		var rot_offset = 30-randf()*60
		new_missile.global_position=holder.global_position
		new_missile.set_velocity(initial_velocity*Vector2.RIGHT.rotated(deg_to_rad(holder.global_rotation_degrees+rot_offset)))
	
		
		var new_missile2 = spawn_thing(ORWYN_FLAME)
		
		var holder2=weapon_holder2
		var rot_offset2 = 30-randf()*60
		new_missile2.global_position=holder2.global_position
		new_missile2.set_velocity(initial_velocity*Vector2.RIGHT.rotated(deg_to_rad(holder2.global_rotation_degrees+rot_offset2)))
	
		await delay(0.025)
	

func snowgrave():
	$"../SnowgraveEffect/AnimationPlayer".play("Activate")
	
func snowgrave2():
	for i in get_tree().get_nodes_in_group("Main"):
		if i.team!=ball.team:
			StatusEffectManager.set_effect(ball,i,"FREEZE",5)
			var data_dict={"DAMAGE":10,
			"ATTACKER":ball,
			"VICTIM":i,
			
			"CRIT_CHANCE":1,
			"CRIT_MULTIPLIER":1,
			"TYPE":["STATUS_EFFECT"],
			"ID":"STATUS_FREEZE",
			}
	
				
			EventManager.hit.emit(data_dict)

func black_hole_spell():
	var black_hole = spawn_thing(BLACK_HOLE)
	
	black_hole.global_position=weapon_holder.global_position
	black_hole.set_velocity(1000*Vector2.RIGHT.rotated(weapon_holder.global_rotation))
	

func magic_missile_small():
	_spawn_missile(0.0,weapon_holder)
	
	_spawn_missile(0.0,weapon_holder2)

##20 DMG THEORETICAL
func magic_missile_big():
	spelling=true
	
	_spawn_missile(-5.0,weapon_holder)
	_spawn_missile(-10.0,weapon_holder)
	_spawn_missile(5.0,weapon_holder)
	_spawn_missile(10.0,weapon_holder)
	
	await delay(1)
	_spawn_missile(-10.0,weapon_holder2)
	_spawn_missile(-5.0,weapon_holder)
	_spawn_missile(10.0,weapon_holder2)
	_spawn_missile(5.0,weapon_holder)
	spelling=false

func weak_heal():
	StatusEffectManager.set_effect(ball,ball,"HEALING",10)

	
@onready var lv = $"../StatsUI/BallStatDisplay/Box/BattleBar/LV"

func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	looper.added_rand_time = 3 - 3*meter_manager.scale_value()
	looper.delay_time = 3 - 2.75*meter_manager.scale_value()
	meter_manager.gain_meter(mana_rate()*delta)
	lv.text="Mana Rate: "+str(mana_rate())
	if meter_manager.meter>=100:
		looper.trigger.emit()
		
func mana_rate():
	return meter_rate + (addition_rate_max-addition_rate_max*(pow(health_manager.health_scale(),3)))

@onready var health_manager = $"../HealthManager"

func _spawn_missile(rot_offset:float,holder:Node2D):
	var new_missile = spawn_thing(OMM)
	
	new_missile.global_position=holder.global_position
	new_missile.set_velocity(1000*Vector2.RIGHT.rotated(holder.global_rotation+rot_offset))
	
func random_cast():
	if casting or spelling:
		return
	
	var id
	var rand_ids = spells.keys()
	while true:
		id = rand_ids.pick_random()
		var data = spells.get(id)
		if data.get("COST")>meter_manager.meter:
			rand_ids.erase(id)
		else:
			cast_spell(data)
			break


var base_cast_delay=0.35
func cast_spell(spell_data:Dictionary):
	var sequence = spell_data["SEQUENCE"]
	meter_manager.lose_meter(spell_data["COST"])
	casting=true
	rotater.rotation_degrees=0.0
	rotater_2.rotation_degrees=180
	sc.add_modifier("Rotater.locked",2,true,"ORWYN_CASTING")
	sc.add_modifier("Ball.velocity",1,0.4,"ORWYN_CASTING")
	
	var cast_length = sequence.size()
	
	var cast_delay = base_cast_delay-0.175*min(cast_length/8.0,1.0)
	var counter=0
	while counter<cast_length:
		SoundQueue.play("res://Sounds/slap-clap.wav",1.1-randf()*0.3,0.6)
		randomize_hands(sequence[counter])
		rotater.visible=false
		rotater_2.visible=false
		orwyn_clap.visible=true
		await delay(cast_delay)
		
		
		SoundQueue.play("res://Sounds/slap-clap.wav",1.1-randf()*0.3,0.4)
		counter+=1
		if !counter<cast_length:
			rotater.rotation_degrees=randf()*360
			rotater_2.rotation_degrees=randf()*360
			
		rotater.visible=true
		rotater_2.visible=true
		orwyn_clap.visible=false
		await delay(cast_delay)
		
	
	sc.remove_modifier("ORWYN_CASTING")
	casting=false
	
	spell_data["CALLABLE"].call()


func randomize_hands(hand_name:String):
	var pose = hand_name
	
	for i in weapon_holder.get_children():
		if i.name=="Hand"+pose:
			i.visible=true
		else:
			i.visible=false
	
	for i in weapon_holder2.get_children():
		if i.name=="Hand"+pose:
			i.visible=true
		else:
			i.visible=false
