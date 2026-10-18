extends BehaviourScript
@onready var rotater = $"../Rotater"
@onready var rotater_2 = $"../Rotater2"
@onready var rotater_3 = $"../Rotater3"
@onready var rotater_4 = $"../Rotater4"

@onready var looper = $Looper
@onready var orwyn_clap = $"../OrwynClap"

@onready var weapon_holder = $"../Rotater/WeaponHolder"
@onready var weapon_holder2 = $"../Rotater2/WeaponHolder"

const OMM = preload("uid://dk4im1epj7fbe")
const ORWYN_FLAME = preload("uid://bsx46sbbevchd")
const ORWYN_ROCKET = preload("uid://c0vrule7k3j37")
const SWORD_ORBITER = preload("uid://cxikwnmmxv83v")
const BLACK_HOLE = preload("uid://b0doarpa4u1jf")
const ORWYN_NUKE = preload("uid://d3onu65gvkb4f")


@onready var rocket_marker = $"../Rotater3/WeaponHolder/Marker2D"
@onready var rocket_launcher = $"../Rotater3/WeaponHolder/RocketLauncher"
@onready var rocket_launcher_2 = $"../Rotater3/WeaponHolder/RocketLauncher2"

var meter_rate=1.5
var addition_rate_max=0
@onready var sword_orbiter = $"../SwordOrbiter"


var spells = {
	##MAGIC MISSILES
	1:{"COST":0,
	"CALLABLE":magic_missile_small,
	"SEQUENCE":["3"]},
	#
	##MAGIC MISSILES STRONG
	2:{"COST":25,
	"CALLABLE":magic_missile_big,
	"SEQUENCE":["3","3","3"]},
	
	##Flamethrower
	3:{"COST":20,
	"CALLABLE":flamethrower,
	"SEQUENCE":["1","1","1"]},
	
	##Rocket Shoot
	4:{"COST":30,
	"CALLABLE":rocket,
	"SEQUENCE":["2","2","2"]},
	#
	##Gun Shoot
	5:{"COST":25,
	"CALLABLE":gun,
	"SEQUENCE":["3","3","3","3"]},
	
	###FREEZE
	6:{"COST":70,
	"CALLABLE":snowgrave,
	"SEQUENCE":["5","4","1","5","2","2","5","1","5"]},

	####Sword small
	7:{"COST":10,
	"CALLABLE":energy_sword,
	"SEQUENCE":["4"]},

	9:{"COST":40,
	"CALLABLE":black_hole_spell,
	"SEQUENCE":["2","2","5","5","2","5"]},
	
	10:{"COST":100,
	"CALLABLE":nuke_spell,
	"SEQUENCE":["1","2","3","4","5","1","2","3","4","5","1","2","3","4","5"]},
	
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

func nuke_spell():
	SoundQueue.play("res://Balls/Fighters/Orwyn/Spells/impact-metallic-hard-hit.wav")
	var new_missile = spawn_thing(ORWYN_NUKE)
	new_missile.set_velocity(600*Vector2.RIGHT.rotated(rotater_3.global_rotation))
	new_missile.global_position=$"../Rotater/WeaponHolder/Hand1".global_position
	ball.add_velocity(300*-Vector2.RIGHT.rotated(rotater_3.global_rotation))

func rocket():
	SoundQueue.play("res://Sounds/reloaded-weapon-weapon-sound-fx_A#.wav",1,2)
	sc.add_modifier("Ball.velocity",1,0.3,"ORW_ROCKET")
	spelling=true
	rotater.visible=false
	rotater_2.visible=false
	rotater_3.visible=true
	rotater_4.visible=false
	rocket_launcher.visible=true
	rocket_launcher_2.visible=false
	
	await delay(3 - 1.5 * (1.0-health_manager.health_scale()))
	rocket_launcher.visible=false
	rocket_launcher_2.visible=true
	
	SoundQueue.play("res://Sounds/railgun-sound_101bpm_D_minor.wav",1,0.6)
	sc.remove_modifier("ORW_ROCKET")
	var new_missile = spawn_thing(ORWYN_ROCKET)
	new_missile.set_velocity(900*Vector2.RIGHT.rotated(rotater_3.global_rotation))
	new_missile.global_position=$"../Rotater3/WeaponHolder/Marker2D".global_position
	ball.add_velocity(600*-Vector2.RIGHT.rotated(rotater_3.global_rotation))
	
	await delay(0.5- 0.25 * (1.0-health_manager.health_scale()))
	rotater.visible=true
	rotater_2.visible=true
	rotater_3.visible=false
	rotater_4.visible=false
	
	spelling=false

const ORWYN_BULLET = preload("uid://dghdusw533v37")

func gun():
	sc.add_modifier("Ball.velocity",1,0.3,"ORW_GUN")
	spelling=true
	rotater.visible=false
	rotater_2.visible=false
	rotater_3.visible=false
	rotater_4.visible=true
	
	await delay(0.7 - 0.4 * (1.0-health_manager.health_scale()))

	for i in range(15):
		SoundQueue.play("res://Sounds/layered-gunshot-7_A_minor.wav",1,0.6)
		var new_bullet = spawn_thing(ORWYN_BULLET)
		new_bullet.set_velocity(900*Vector2.RIGHT.rotated(rotater_4.global_rotation + randf_range(-0.4,0.4)))
		new_bullet.global_position=$"../Rotater4/WeaponHolder/Marker2D".global_position
		await delay(0.08- 0.06 * (1.0-health_manager.health_scale()))
	
	sc.remove_modifier("ORW_GUN")
	
	rotater.visible=true
	rotater_2.visible=true
	rotater_3.visible=false
	rotater_4.visible=false
	
	spelling=false
	
func flamethrower():
	SoundQueue.play("res://Sounds/flame-woosh.wav",1,2)
	spelling=true
	flame_loop()
	sc.add_modifier("Rotater.rotation_rate",1,1.7,"ORW_FLAMETHROWER")
	sc.add_modifier("Rotater.bounce_spin_boost",1,0.2,"ORW_FLAMETHROWER")
	#sc.add_modifier("Ball.velocity",1,0.3,"ORW_FLAMETHROWER")
	await delay(3 - 1.5 * (1.0-health_manager.health_scale()))
	spelling=false
	sc.remove_modifier("ORW_FLAMETHROWER")

func flame_loop():
	while spelling==true:
		var initial_velocity=950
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
	
		await delay(0.04 - 0.02 * (1.0-health_manager.health_scale()))
	

func snowgrave():
	$"../SnowgraveEffect/AnimationPlayer".play("Activate")
	
func snowgrave2():
	for i in get_tree().get_nodes_in_group("Main"):
		if i.team!=ball.team:
			StatusEffectManager.set_effect(ball,i,"FREEZE",10)
			var data_dict={"DAMAGE":15,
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
	
	SoundQueue.play("res://Sounds/melodic-synth-spell.wav",1,0.4)
	spelling=true
	#for i in range(int(1 + 3*(1-health_manager.health_scale()))):
	_spawn_missile(0.0,weapon_holder)
	_spawn_missile(0.0,weapon_holder2)
	await delay(0.15)
	spelling=false

##20 DMG THEORETICAL
func magic_missile_big():
	spelling=true
	
	SoundQueue.play("res://Sounds/melodic-synth-spell.wav",1,0.4)
	_spawn_missile(-5.0,weapon_holder)
	_spawn_missile(-10.0,weapon_holder)
	await delay(0.25)
	SoundQueue.play("res://Sounds/melodic-synth-spell.wav",1,0.4)
	_spawn_missile(5.0,weapon_holder)
	_spawn_missile(10.0,weapon_holder)
	
	await delay(0.15)
	spelling=false

func weak_heal():
	StatusEffectManager.set_effect(ball,ball,"HEALING",10)

	
@onready var lv = $"../StatsUI/BallStatDisplay/Box/BattleBar/LV"

func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	looper.delay_time = 3.5 - 2.85*(1.0-health_manager.health_scale())
	meter_manager.gain_meter(mana_rate()*delta)
	lv.text="Cast Delay: "+str(round(looper.delay_time*10)/10)
	if meter_manager.meter>=100:
		cast_spell(spells[10])
		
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
	
	var cast_delay = (base_cast_delay-0.175*min(cast_length/8.0,1.0) )/( 1.0 + (1.0 * (1.0-health_manager.health_scale())))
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
