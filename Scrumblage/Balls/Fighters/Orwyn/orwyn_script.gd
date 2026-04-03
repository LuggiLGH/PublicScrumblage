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

@onready var rocket_marker = $"../Rotater3/WeaponHolder/Marker2D"
@onready var rocket_launcher = $"../Rotater3/WeaponHolder/RocketLauncher"
@onready var rocket_launcher_2 = $"../Rotater3/WeaponHolder/RocketLauncher2"



var spells = {
	##MAGIC MISSILES
	1:{"COST":5,
	"CALLABLE":magic_missile_small,
	"SEQUENCE":["2"]},
	
	##MAGIC MISSILES STRONG
	2:{"COST":50,
	"CALLABLE":magic_missile_big,
	"SEQUENCE":["2","3","2","3","2"]},
	#
	###Flamethrower
	3:{"COST":25,
	"CALLABLE":flamethrower,
	"SEQUENCE":["5","1"]},
	
	##Rocket Shoot
	4:{"COST":35,
	"CALLABLE":rocket,
	"SEQUENCE":["5","5","5"]},
	
}
@onready var meter_manager = $"../MeterManager"
var casting=false
var spelling=false

func _ready():
	super()
	looper.trigger.connect(random_cast)

	spells.get(1)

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
	var new_missile = ORWYN_ROCKET.instantiate()
	ball.get_parent().add_child(new_missile)
	new_missile.global_position=rocket_marker.global_position
	new_missile.set_velocity(900*Vector2.RIGHT.rotated(rotater_3.global_rotation))
	new_missile.set_team(ball.team)
	ball.add_velocity(600*-Vector2.RIGHT.rotated(rotater_3.global_rotation))
	
	await delay(1)
	rotater.visible=true
	rotater_2.visible=true
	rotater_3.visible=false
	
	
	await delay(0.5)
	spelling=false
	
func flamethrower():
	spelling=true
	flame_loop()
	sc.add_modifier("Rotater.rotation_rate",1,1.6,"ORW_FLAMETHROWER")
	sc.add_modifier("Rotater.bounce_spin_boost",1,0.2,"ORW_FLAMETHROWER")
	#sc.add_modifier("Ball.velocity",1,0.3,"ORW_FLAMETHROWER")
	await delay(3)
	spelling=false
	sc.remove_modifier("ORW_FLAMETHROWER")

func flame_loop():
	while spelling==true:
		var initial_velocity=900
		var new_missile = ORWYN_FLAME.instantiate()
		ball.get_parent().add_child(new_missile)
		var holder=weapon_holder
		var rot_offset = 30-randf()*60
		new_missile.global_position=holder.global_position
		new_missile.set_velocity(initial_velocity*Vector2.RIGHT.rotated(deg_to_rad(holder.global_rotation_degrees+rot_offset)))
		new_missile.set_team(ball.team)
		
		var new_missile2 = ORWYN_FLAME.instantiate()
		ball.get_parent().add_child(new_missile2)
		var holder2=weapon_holder2
		var rot_offset2 = 30-randf()*60
		new_missile2.global_position=holder2.global_position
		new_missile2.set_velocity(initial_velocity*Vector2.RIGHT.rotated(deg_to_rad(holder2.global_rotation_degrees+rot_offset2)))
		new_missile2.set_team(ball.team)
		await delay(0.075)
	

func snowgrave():
	for i in get_tree().get_nodes_in_group("Main"):
		if i.team!=ball.team:
			StatusEffectManager.set_effect(i,"FREEZE",15)

func magic_missile_small():
	_spawn_missile(0.0,weapon_holder)
	
	_spawn_missile(0.0,weapon_holder2)

##20 DMG THEORETICAL
func magic_missile_big():
	_spawn_missile(-5.0,weapon_holder)
	_spawn_missile(5.0,weapon_holder)
	_spawn_missile(-10.0,weapon_holder)
	_spawn_missile(-20.0,weapon_holder)
	_spawn_missile(10.0,weapon_holder)
	_spawn_missile(20.0,weapon_holder)
	
	_spawn_missile(-5.0,weapon_holder2)
	_spawn_missile(5.0,weapon_holder2)
	_spawn_missile(0.0,weapon_holder2)
	_spawn_missile(-10.0,weapon_holder2)
	_spawn_missile(-20.0,weapon_holder)
	_spawn_missile(10.0,weapon_holder2)
	_spawn_missile(20.0,weapon_holder)

func weak_heal():
	StatusEffectManager.set_effect(ball,"HEALING",10)

	

func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	meter_manager.gain_meter(3*delta)

func _spawn_missile(rot_offset:float,holder:Node2D):
	var new_missile = OMM.instantiate()
	ball.get_parent().add_child(new_missile)
	new_missile.global_position=holder.global_position
	new_missile.set_velocity(1000*Vector2.RIGHT.rotated(holder.global_rotation+rot_offset))
	new_missile.set_team(ball.team)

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
	
	var cast_delay = base_cast_delay-0.25*min(cast_length/8.0,1.0)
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
