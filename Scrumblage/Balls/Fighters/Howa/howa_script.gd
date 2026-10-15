extends BehaviourScript

const HOWASOUL = preload("uid://bbr3hlkcl7jnb")
@onready var looper: Node = $Looper
@onready var danger_zone: Area2D = $"../Visuals/DangerZone"
var ability_active:bool=false
@onready var autogain: Node = $Autogain
@onready var meter_manager: MeterManager = $"../MeterManager"
@onready var looper_arm: Node = $LooperArm

func _ready():
	super()
	looper.trigger.connect(steal_prox)
	weapon_holder_2.visible = false
	autogain.meter_full.connect(trigger_ability)
	looper_arm.trigger.connect(gravity_grab)
	
func sfx1():
	SoundQueue.play("res://Balls/Fighters/Howa/industrial-drum-thin-plate_G_minor.wav")
	
func sfx2():
		SoundQueue.play("res://Balls/Fighters/Howa/glove pull.wav")
		
		SoundQueue.play("res://Balls/Fighters/Howa/synth-pluck-dark.wav")
	
@onready var weapon_hitbox: Hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var ability_sword: Sprite2D = $"../Rotater/WeaponHolder2/AbilitySword"
@onready var minisword: Node2D = $"../Rotater/WeaponHolder2/Minisword"

@onready var health_manager: HealthManager = $"../HealthManager"
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var gpu_particles_2d: GPUParticles2D = $GPUParticles2D

func gravity_grab():
	
	if ability_active:
		return
	if ball.skin=="Halloween":
		animation_player.play("HalloweenPull")
	
	else:
		animation_player.play("Pull")

func tug_guy():
	health_manager.add_armor(1)
	var guy = Global.closest_ball(ball)
	if guy==null:
		return
	
	#StatusEffectManager.set_effect(guy,"STUNNED",0.5)
	drag_target = guy
	await delay(3)
	drag_target=null
var drag_target:BallBodyBase
@onready var default: Node2D = $"../Visuals/Default"

func trigger_ability():
	if ability_active:
		return
	default.set_visual("Special")
	SoundQueue.play("res://Balls/Fighters/Howa/ut99-nether-animal-echo-sound_F#.wav")
	ability_active=true
	afterimager.active=true
	meter_manager.clear_meter()
	ball.set_velocity(ball.get_velocity().normalized())
	danger_zone.visible=false
	weapon_hitbox.visible=false
	ability_sword.visible=true
	soulsword.visible=false
	sc.set_base_stat("Mood.disabled",true)
	sc.set_base_stat("Hitbox.active",false)
	sc.set_base_stat("HitboxDamagerSoul.hitstop_scale",1)
	sc.set_base_stat("Ball.mass",9)
	sc.set_base_stat("HitProcessor.immune",true)
	sc.set_base_stat("Ball.velocity",100)
	sc.set_base_stat("Rotater.rotation_rate",0.1)
	sc.set_base_stat("Rotater.normalizer_rate",5)
	sc.set_base_stat("Rotater.bounce_spin_boost",0)
	sc.set_base_stat("HitboxSoul.tick_wait",0.15)
	sc.set_base_stat("HitboxDamagerSoul.damage",5)
	sc.set_base_stat("HitboxDamagerSoul.knockback",0)
	sc.set_base_stat("HitboxDamagerSoul.directional_strength",0.25)
	rotater.adjust_a_velocity(22)
	minisword.visible=false
	update_visuals()

func end_ability():
	set_soul(0.0)
	
	default.set_visual("Default")
	ability_active=false
	afterimager.active=false
	danger_zone.visible=true
	weapon_hitbox.visible=true
	ability_sword.visible=false
	soulsword.visible=true
	sc.set_base_stat("HitProcessor.immune",false)
	sc.set_base_stat("Mood.disabled",false)
	sc.set_base_stat("Hitbox.active",true)
	sc.set_base_stat("HitboxDamagerSoul.hitstop_scale",0)
	sc.set_base_stat("Ball.mass",3)
	sc.set_base_stat("HitboxDamager.knockback",30)
	sc.set_base_stat("Ball.velocity",260)
	sc.set_base_stat("Rotater.rotation_rate",0.5)
	sc.set_base_stat("Rotater.bounce_spin_boost",0)
	sc.set_base_stat("Rotater.normalizer_rate",13)
	sc.set_base_stat("HitboxSoul.tick_wait",0.4)
	sc.set_base_stat("HitboxDamagerSoul.damage",3)
	sc.set_base_stat("HitboxDamagerSoul.directional_strength",1)
	minisword.visible=true
	
	update_visuals()

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	%SoulIcon.rotation_degrees+20*delta
	gravity_streak.emitting=false
	if drag_target!=null:
		drag_target.add_velocity(drag_target.global_position.direction_to(ball.global_position)*2300*delta)
		gravity_streak.emitting=true
		gravity_streak.global_position=drag_target.global_position
		var dir = gravity_streak.global_position.direction_to(ball.global_position)
		gravity_streak.process_material.direction = Vector3(dir.x, dir.y, 0)
	energy_emit.emitting=ability_active
	if ability_active:
		if abs(rotater.get_a_velocity())<2.5:
			end_ability()
	ghost_after.active=abs(rotater.get_a_velocity())>3.5 and !ability_active and weapon_holder_2.visible==true
	%Autogain.gain_rate = 4+4*pow(clamp(soul_count/24.0,0,1),1.5)
	
@onready var ghost_after: Node = $"../Rotater/WeaponHolder2/GhostAfter"

@onready var gravity_streak: GPUParticles2D = $GravityStreak
@onready var energy_emit: GPUParticles2D = $"../EnergyEmit"

func steal_prox():
	if ability_active:
		return
	for i in danger_zone.get_overlapping_bodies():
		if i.team == ball.team:
			continue
		var data_dict={"DAMAGE":0.1,
			"ATTACKER":ball,
			"VICTIM":i,
			"SFX":"res://Balls/Fighters/Howa/fire-hi-hat-vol-3-glitchy-hiss.wav",
			"TYPE":["AURA"],
			"MUTE":false,
			"HITSTOP_SCALE":0.0}
		EventManager.hit.emit(data_dict)
	
func hit_process(data:Dictionary):
	if ability_active:
		return
	var attacker = data["ATTACKER"]
	var victim:BallBodyBase = data["VICTIM"]
	var type = data["TYPE"]
	if attacker != ball or !type.has("AURA"):
		return
	assign_soul(victim)
	
func assign_soul(victim):
	if !is_instance_valid(victim):
		return
	if !is_instance_valid(ball):
		return
	var soul = spawn_thing(HOWASOUL)
	soul.global_position = victim.global_position
	soul.behaviour_script.hones = ball
	soul.behaviour_script.value = victim.get_value_scale()
	await get_tree().physics_frame
	
	if !is_instance_valid(victim):
		return
	if !is_instance_valid(ball):
		return
	soul.set_velocity(ball.global_position.direction_to(victim.global_position)*820.0)
	
@onready var soul_counter: Label = $"../StatsUI/BallStatDisplay/Box/BattleBar/SoulCount"
@onready var weapon_holder_2: Node2D = $"../Rotater/WeaponHolder2"
@onready var afterimager: Node = $"../Rotater/WeaponHolder2/Afterimager"

var soul_count:float=0
@onready var rotater: Rotater = $"../Rotater"

func gain_soul(valu:float):
	
	SoundQueue.play("res://Balls/Fighters/Howa/bloop-fx.wav")
	set_soul(soul_count+valu/2.0)
	if ability_active:
		return
	rotater.adjust_a_velocity(12)
	
	
func set_soul(val):
	soul_count=val
	soul_counter.text=str(round(soul_count*10.0)/10.0)
	update_visuals()
	
func update_visuals():
	
	if ability_active:
		sc.set_base_stat("WeaponHolderSoul.scale",Vector2(0.4 + 0.6*calc_scale()+0.2,0.5 + 0.1*calc_scale()+0.2))
		return
	
	if soul_count>=3:
		weapon_holder_2.visible = true
	else:
		weapon_holder_2.visible = false
	sc.set_base_stat("HitboxSoul.active",soul_count>=3)
	sc.set_base_stat("WeaponHolderSoul.scale",Vector2(0.6 + 0.65*calc_scale(),0.5 + 0.2*calc_scale()))
	
	if weapon_holder_2.visible==false:
		return
	
	ability_sword.visible=false
	if soul_count<12:
		soulsword_3.visible=true
		soulsword_2.visible=false
		soulsword.visible=false
	elif soul_count<18:
		soulsword_3.visible=false
		soulsword_2.visible=true
		soulsword.visible=false
	else:
		soulsword_3.visible=false
		soulsword_2.visible=false
		
		if soul_count>=3:
			soulsword.visible=true
		else:
			soulsword.visible=false
		
		
@onready var soulsword: Sprite2D = $"../Rotater/WeaponHolder2/Minisword/Soulsword"
@onready var soulsword_2: Sprite2D = $"../Rotater/WeaponHolder2/Minisword/Soulsword2"
@onready var soulsword_3: Sprite2D = $"../Rotater/WeaponHolder2/Minisword/Soulsword3"

func calc_scale():
	return max(0,soul_count-5)/13.0
