## Behaviour script for smacky
## BHs should contain all the unique functionality of ball

extends BehaviourScript

## Grabbing reference to elements manipulated/referenced from in code
@onready var meter_manager = $"../MeterManager"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var rotater = $"../Rotater"
@onready var rotater2 = $"../Rotater2"
@onready var hit_processor = $"../HitProcessor"
@onready var gain_hit: Node = $GainHit
@onready var art_fake = $"../StatsUI/BallStatDisplay/VsSplash/SPLASHART/TextureRect"
@onready var art_unfaked = $"../StatsUI/BallStatDisplay/VsSplash/SPLASHART/TextureRectReal"
@onready var clash_bouncer = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/ClashBouncer"
@onready var miroball = $".."

var lball_res = load("uid://ylit7y72lol0") ## Miro Magic
var slball_res = load("uid://dik0wcvqvj6ex") ## Miro Super Magic

## Flag for if we are using our ability
var maxlevel:bool=false
var level2:bool=false

## On ready, connect to our gain_hit node
## Link to a check, so every time we gain meter
## we check if we are full to trigger ability
func _ready():
	super()
	clash_bouncer.clash.connect(mid_gain)
	$Looper.trigger.connect(specialaction)
	gain_hit.gained.connect(super_check)
	await(0.1)
	sc.set_base_stat("HitProcessor.damage_scale", 0.6)

## If meter is full trigger
func super_check(meter_value):
	if meter_value>=100 and !maxlevel:
		levelup()

## We set flag, and disable our gain_hit node
## Use StatControll (sc) to update our stat values

func mid_gain():
	if maxlevel==false and level2==false:
		meter_manager.gain_meter(10)
	if level2==true and maxlevel==false:
		meter_manager.gain_meter(5)
	if maxlevel == true:
		meter_manager.gain_meter(2)
	

func specialaction():
	var i = randf_range(0.0, 1.0)
	var s:int = 1

	if maxlevel==true:
		s = randi_range(1,2)

	if i < 0.8 and s==1:
		if level2==true and s==1:
			if maxlevel==true:
				SoundQueue.play("res://Sounds/weapon-shot-boomy-hit_A.wav",2,0.5)
				var dir3 = Global.dir_closest_ball(ball)
				if dir3 == Vector2.ZERO or true:
					dir3 = Vector2.RIGHT.rotated(rotater2.rotation)
					var newb3 = spawn_thing(lball_res)
					newb3.behaviour_script.miro = ball
					newb3.behaviour_script.lvmax=true
					newb3.set_velocity(dir3 * 3000)
					await delay(0.2)

			SoundQueue.play("res://Sounds/weapon-shot-boomy-hit_A.wav",2,0.5)
			var dir2 = Global.dir_closest_ball(ball)
			if dir2 == Vector2.ZERO or true:
				dir2 = Vector2.RIGHT.rotated(rotater2.rotation)
				var newb2 = spawn_thing(lball_res)
				newb2.behaviour_script.miro = ball
				newb2.behaviour_script.lvmax=true
				newb2.set_velocity(dir2 * 3000)
				await delay(0.2)

		SoundQueue.play("res://Sounds/weapon-shot-boomy-hit_A.wav",2,0.5)
		var dir = Global.dir_closest_ball(ball)
		if dir == Vector2.ZERO or true:
			dir = Vector2.RIGHT.rotated(rotater2.rotation)
			var newb = spawn_thing(lball_res)
			if level2==true:
				newb.behaviour_script.lvmax=true
			newb.behaviour_script.miro = ball
			newb.set_velocity(dir * 3000)
		#shoot
		return

	if i < 0.8 and maxlevel==true and s==2:
		SoundQueue.play("res://Sounds/weapon-shot-boomy-hit_A.wav",0.4,0.8)
		var dir = Global.dir_closest_ball(ball)
		if dir == Vector2.ZERO or true:
			dir = Vector2.RIGHT.rotated(rotater2.rotation)
			var newb = spawn_thing(slball_res)
			newb.set_velocity(dir * 400)
		#shoot
		return

	else:
		sc.add_modifier("Rotater.rotation_rate",2,10,"SPIN")
		sc.add_modifier("HitProcessor.damage_scale",2,1,"SPIN")
		SoundQueue.play("res://Sounds/wind-slash-sfx_A.wav",1,0.7)
		$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/SpinMove".visible = true
		await delay (2)
		$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/SpinMove".visible = false
		sc.remove_modifier("SPIN")
		sc.set_base_stat("Rotater.aiming",true)
		await delay (0.2)
		sc.set_base_stat("Rotater.aiming",false)
		#spin attack
		return

func levelup():
	if level2==false:
		level2=true
		%GooBoom.emitting=true
		SoundQueue.play("res://Sounds/smackerel.wav", 1, 0.7)
		SoundQueue.play("uid://deoo5tgpludhg", 0.7, 0.7)
		%LevelUp_Popup.emitting = true
		HitstopManager.set_histop(0.65)
		sc.set_base_stat("HitboxDamager.damage",3)
		sc.set_base_stat("HitboxDamager.crit_chance", 0.25)
		sc.set_base_stat("Rotater.rotation_rate",3.5)
		sc.set_base_stat("Rotater.bounce_spin_boost",7.0)
		sc.set_base_stat("ClashBouncer.cleave", true)
		sc.set_base_stat("HitProcessor.damage_scale", 0.75)
		sc.set_base_stat("Rotater.normalizer_rate",40)
		meter_manager.meter=20
		return

	if maxlevel==false and level2==true:
		maxlevel=true
		%GooBoom.emitting=true
		SoundQueue.play("res://Sounds/smackerel.wav", 1, 0.7)
		SoundQueue.play("uid://deoo5tgpludhg", 0.7, 0.7)
		%LevelUp_Popup.emitting = true
		HitstopManager.set_histop(0.65)
		$"../Visuals/Default/Default/MaxLevel".visible=true
		%MaxLevelIco.visible=true
		$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon".visible = false
		$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/WeaponMax".visible = true
		sc.set_base_stat("HitboxDamager.damage",4)
		sc.set_base_stat("HitboxDamager.crit_chance", 0.5)
		sc.set_base_stat("Rotater.rotation_rate",2.5)
		sc.set_base_stat("Rotater.bounce_spin_boost",25.0)
		sc.set_base_stat("ClashBouncer.ignore_clash", true)
		sc.set_base_stat("ClashBouncer.cleave", true)
		sc.set_base_stat("ClashBouncer.projectile_deflecter",true)
		sc.set_base_stat("HitProcessor.damage_scale", 1)
		sc.set_base_stat("Rotater.normalizer_rate",50)
		gain_hit.multiplier=1.0

## Resets our stat values to default
func leveldown():
	maxlevel=false
	level2=false
	gain_hit.enabled=true
	$"../Visuals/Default/Default/MaxLevel".visible=false
	%MaxLevelIco.visible=false
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon".visible = true
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/WeaponMax".visible = false
	gain_hit.multiplier=6.0
	sc.set_base_stat("Rotater.rotation_rate",4.5)
	sc.set_base_stat("Rotater.normalizer_rate",11)
	sc.set_base_stat("Rotater.bounce_spin_boost",4.0)
	sc.set_base_stat("HitboxDamager.crit_chance", 0.065)
	sc.set_base_stat("HitboxDamager.damage",3)
	sc.set_base_stat("ClashBouncer.cleave",false)
	sc.set_base_stat("ClashBouncer.projectile_deflecter",false)
	sc.set_base_stat("HitProcessor.damage_scale", 0.6)
	sc.set_base_stat("ClashBouncer.ignore_clash", false)
	
## Every frame check if we are big
## If we are big lose meter and update our scale to match
## Else shrink
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return

## Visuals (separate for organization over optimization)
	if !maxlevel and !level2:
		%Glitches.color == Color("ffffffff")
		%Glitches2.emitting=false
		%Glitches3.emitting=false
	if level2 and !maxlevel:
		%Glitches.color == Color("dfe300ff")
		%Glitches2.emitting=false
		%Glitches3.emitting=false
	if maxlevel:
		%Glitches2.emitting=true
		%Glitches3.emitting=true
		%Glitches.color == Color("ff3700ff")


	if level2 and !maxlevel:
		meter_manager.lose_meter(3.5*delta)
		
		var size_lerp :float= lerpf(ball.ball_scale,1.5,delta)
		sc.set_base_stat("WeaponHolder.scale",size_lerp*Vector2(1.5,1.5))
	if maxlevel and level2:
		meter_manager.lose_meter(15*delta)
		## If our meter is empty, unbiggify

		## Note: ball_scale will automatically scale rotater, which contain weapons
		## Doing both here will scale twice in total
		var size_lerp :float= lerpf(ball.ball_scale,4,delta)
		sc.set_base_stat("WeaponHolder.scale",size_lerp*Vector2(1.5,1.5))
	else:
		if !level2:
			var size_lerp :float= lerpf(ball.ball_scale,1,delta)
			sc.set_base_stat("WeaponHolder.scale",size_lerp*Vector2(1,1))
	if (maxlevel or level2) and meter_manager.meter<=0:
		leveldown()

var unfaked:bool=false
func unfake():
	if unfaked==true:
		return
	art_fake.visible = false
	art_unfaked.visible = true
	$"../Visuals/Faker".visible = false
	$"../Visuals/Default/Default/Goo".emitting = true
	$"../StatsUI/BallStatDisplay/Box/DescriptionBox/Name".text = "MIRO THE MIMIC"
	$"../StatsUI/BallStatDisplay/Box/DescriptionBox/Description".text = "An imitator of Hiro, it Levels-up from fighting, however it is unstable and will power down after a while. He will NOT come back."
	$"../StatsUI/BallStatDisplay/Box/BattleBar/IconFake".visible = false
	EventManager.special_move(ball,null,"res://Sounds/smackerel.wav")
	unfaked = true

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim=data["VICTIM"]
	
	if ball==victim:
		unfake()
		
