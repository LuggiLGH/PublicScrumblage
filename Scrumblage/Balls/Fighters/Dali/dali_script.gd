
extends BehaviourScript

@onready var meter_manager = $"../MeterManager"
@onready var rotater = $"../Rotater"
@onready var hit_processor = $"../HitProcessor"
@onready var gain_hit: Node = $GainHit
@onready var auto_gain: Node = $AutoGain
@onready var dotted_lines: Sprite2D = $"../DottedLines"
@onready var stacks_label: Label = $"../StatsUI/BallStatDisplay/BattleBar/StacksLabel"
var countering
var charge_slash_time = false
var actually_charging = false
var cant_grapple_still_sorry = false
var counter_stacks = 0
var victim_array = []

@onready var slash_hitbox: Hitbox = $"../SlashHitbox"
@onready var counter_weapon: Sprite2D = $"../SlashHitbox/CounterWeapon"

@onready var finisher_hitbox: Hitbox = $"../FinisherHitbox"

@onready var weapon_hitbox: Hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var weapon: Sprite2D = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon"

@onready var slash_particle: GPUParticles2D = $"../SlashParticle"
@onready var dash_particle: GPUParticles2D = $"../DashParticle"
@onready var finisher_damager: HitboxDamager = $"../SlashHitbox/HitboxDamager"

@onready var afterimager: Node = $Afterimager

@onready var highlight: PointLight2D = $"../Node/Highlight"
@onready var unlight: Sprite2D = $"../Node/Unlight"



func _ready():
	super()
	$CounterLooper.trigger.connect(counter)
	auto_gain.meter_full.connect(charge_slash)
	ball.bounce_wall.connect(end_early)

func _process(_delta):
	var visual_stacks = 8 + (counter_stacks * 2)
	stacks_label.text = str(visual_stacks)

func counter():
	if !Global.can_act(ball) or countering or cant_grapple_still_sorry:
		return
	
	if charge_slash_time == true:
		return
	
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
	ball.set_velocity(dir*(ball.get_velocity().length()))
	
	sc.add_modifier("HitProcessor.crit_immune",2,true,"DaliCounter")
	sc.add_modifier("Ball.velocity",1,0.1,"DaliCounter")
	
	dotted_lines.visible= true
	counter_weapon.visible= true
	countering=true
	no_weapon()
	
	sc.set_base_stat("HitProcessor.damage_scale",0.01)
	await delay(0.7)
	uncounter()

func uncounter():
	if countering==true:
		sc.remove_modifier("DaliCounter")
		sc.set_base_stat("HitProcessor.damage_scale",1)
		dotted_lines.visible= false
		counter_weapon.visible= false
		countering=false
		yes_weapon()

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var id = data["ID"]
	
	if victim == ball:
		if behaviour_active==false:
			return
		if countering and attacker is BallBodyBase:
			counter_stacks += 1
			SoundQueue.play("res://Balls/Fighters/Dali/slash.wav",1,0.7)
			meter_manager.gain_meter(7)
			counter_weapon.visible= false
			slash_hitbox.active = true
			slash_particle.emitting = true
			await delay(0.2)
			slash_hitbox.active = false
			uncounter()
	if attacker == ball and actually_charging == true:
		dash_particle.emitting = true
		##SoundQueue.play("res://Balls/Fighters/Dali/slash.wav",1,0.7)
		victim_array.append(victim)
		StatusEffectManager.set_effect(victim,"STUNNED",10)

func charge_slash():
	uncounter()
	no_weapon()
	highlightArena()
	charge_slash_time = true
	cant_grapple_still_sorry = true
	SoundQueue.play("res://Balls/Fighters/Dali/unsheathe.wav",1,0.7)
	meter_manager.clear_meter()
	sc.set_base_stat("Ball.dodge_rate",1)
	sc.add_modifier("Mood.disabled",2,true,"Charging")
	sc.add_modifier("Ball.bounce_speed_boost",1,0.0,"Charging")
	sc.add_modifier("Ball.velocity",1,0.1,"Buildup")
	sc.add_modifier("Ball.normalizer_speed_down",2,5,"Buildup")
	await delay(0.7)
	afterimager.active = true
	actually_charging = true
	SoundQueue.play("res://Balls/Fighters/Dali/dash.wav",1,0.7)
	##var slash_damage = 4 + counter_stacks
	##print(slash_damage)
	##sc.set_base_stat("FinisherSlash.damage",slash_damage)
	finisher_hitbox.active = true
	sc.remove_modifier("Buildup")
	sc.set_base_stat("Ball.ball_collide",false)
	
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
	ball.set_velocity(dir*(2500))
	sc.add_modifier("Ball.normalizer_speed_down",2,7,"Charging")
	
	await delay(0.7)
	if charge_slash_time == false:
		return
	print("ending normal")
	end_slash()

func end_early(testVar):
	if actually_charging == false:
		return
	print("ending early")
	end_slash()

func end_slash():
	afterimager.active = false
	finisher_hitbox.active = false
	sc.set_base_stat("Ball.ball_collide",true)
	charge_slash_time = false
	actually_charging = false
	await delay(0.3)
	unlightArena()
	cant_grapple_still_sorry = false
	sc.set_base_stat("Ball.dodge_rate",0)
	sc.remove_modifier("Charging")
	delayed_damage()
	yes_weapon()

func delayed_damage():
	##print(victim_array)
	for i in victim_array:
		print(i)
		#I'm 90% sure this checks if they're already dead. Probably. Hopefully.
		if is_instance_valid(i):
			var slash_damage = 4 + counter_stacks
			var data_dict={"DAMAGE":slash_damage,
				"ATTACKER":ball,
				"VICTIM":i,
				"KNOCKBACK":0.0,
				"DIRECTION":Vector2(0.0,0.0),
				"DIR_STRENGTH":0.0,
				"SELF_KNOCKBACK":0.0,
				"CRIT_CHANCE":100,
				"CRIT_MULTIPLIER":2.0,
				"TYPE":[],
				"ID":"FinisherDelaySlash",
				"SFX":"res://Balls/Fighters/Dali/slash.wav",
				"MUTE":false,
				"HITSTOP_SCALE":2.0}
			EventManager.hit.emit(data_dict)
			ParticleSpawner._spawn_particle_effect(load("uid://bgkm52o3ow3o7"),i.global_position)
			StatusEffectManager.set_effect(i,"STUNNED",-10)
	if victim_array.size() > 0:
		SoundQueue.play("res://Balls/Fighters/Dali/slash.wav",1,1.2)
	victim_array = []

func no_weapon():
	weapon_hitbox.active = false
	weapon.visible = false

func yes_weapon():
	weapon_hitbox.active = true
	weapon.visible = true

func highlightArena():
	highlight.visible = true
	unlight.visible = true

func unlightArena():
	highlight.visible = false
	unlight.visible = false
