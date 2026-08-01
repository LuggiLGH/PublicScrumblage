extends BehaviourScript

var level :float= 1

@onready var meter_manager = $"../MeterManager"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var rotater = $"../Rotater"
@onready var hit_processor = $"../HitProcessor"
@onready var clash_bouncer: ClashBouncer = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/ClashBouncer"
@onready var Hiro = $".."
@onready var hitbox_damager:Node = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/HitboxDamager"

var f_res = load("res://Balls/Fighters/Hiro/SuperHiro/SuperSlash.tscn")
var counter: float = 0.0
var fb_dmg = 4

func _ready():
	super()
	sc = ball.stat_controller
	clash_bouncer.clash.connect(mid_gain)
	$Looper.trigger.connect(fire_ball_cast)
	if get_node_or_null("GainHurt")!=null:
		$GainHurt.multiplier = level_scaler()*2.5

## Calculates how to scale meter gain
## Based off level
func level_scaler() -> float:
	var scale = 1.0
	if level < 4:
		scale = pow(float(3 - level) / 3.0, 1.3)
	return scale
@onready var meterbar: TextureProgressBar = $"../StatsUI/BallStatDisplay/Box/BattleBar/Meterbar"
@onready var health_manager: HealthManager = $"../HealthManager"

## Check if meter is full to level up
func _physics_process(_delta):
	
	if level>=3 and level<99:
		meter_manager.set_meter(level)
		
	if HitstopManager.hitstopped:
		return
	
	##If we are past levels 1-3
	if level>=3:
		#%Autogain.gain_rate = 15+15*clampf(level/100.0,0,1)
		var hue = fmod(Time.get_ticks_msec() / 300.0 * 0.25, 1.0)
		meterbar.tint_progress = Color.from_hsv(hue, 0.85, 1.0)
		%LV.self_modulate = Color.from_hsv(hue, 0.85, 1.0)
		
		var progress = clampf(level / 99.0, 0.0, 1.0)
		var min_freq = 0.8
		var max_freq = 3.0
		var min_amp = 0.04
		var max_amp = 0.22

		var freq = lerp(max_freq,min_freq, progress)
		var amp = lerp(min_amp, max_amp, progress)

		var t = Time.get_ticks_msec() / 1000.0
		var pulse = 1.0 + amp * sin(t * freq * TAU)

		## Base scale grows too, so 99 isn't just faster — it's bigger overall
		var base_scale = lerp(1.0, 1.4, progress)

		%LV.scale = Vector2.ONE * base_scale * pulse
		
		if level<99:
			level+=_delta*(35*pow(1.0-health_manager.health_scale(),2.5))
			if %LV.text !="LV." + str(int(level)):
				%LV.text = "LV." + str(int(level))
				SoundQueue.play("res://Balls/Fighters/Hiro/SuperHiro/perc-distant-ting.wav",1+0.65*pow(level/99.0,1.5),1.2)
			if level>=99:
				level=99
				max_level()
				meter_manager.clear_meter()
		else:
			sc.set_base_stat("EnergyHitbox.tick_wait",0.2-0.18*pow(clampf(abs(rotater.get_a_velocity())/10.0,0,1),0.25))
			#print(0.2-0.18*pow(clampf(abs(rotater.get_a_velocity())/10.0,0,1),0.5))
			$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/WeaponMax/InsideMax".modulate = Color.from_hsv(hue, 0.85, 1.0)
		if meter_manager.is_full():
				fire_ball_cast()
				meter_manager.clear_meter()

	else:
		if meter_manager.is_full():
			level_up()
				
	#if level == 3:
		#meter_manager.meter += 5

## ★ I was gonna have a setting to make Hiro's level 4 attacks do status effect damage but I got lazy so you decide if he does or not 🤷‍♂️

## Gain meter off clashes
func mid_gain():
	meter_manager.gain_meter(5 * level_scaler())

## If fireball hits, gain meter
func fhit(amt: float, fball):
	if fball.team == ball.team:
		meter_manager.gain_meter(amt * level_scaler())

func normalize():
	await delay(0.5)
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/CollisionShape2D".disabled=false
	
	$"../Rotater/WeaponHolder/WeaponFlipper/EnergyOverlay/CollisionShape2D".disabled=false
	#$"../Rotater".aiming=false
	$"../Rotater/Slashing".stop()
	%BigBoom.emitting=true
	$"../Rotater/SwordHilt".visible=true
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual".visible=true


func fire_ball_cast():
	var cast_amount = level
	#rotater.aiming=true
	await delay(0.3)
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual".visible=false
	$"../Rotater/SwordHilt".visible=false
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/CollisionShape2D".disabled=true
	$"../Rotater/WeaponHolder/WeaponFlipper/EnergyOverlay/CollisionShape2D".disabled=true
	$"../Rotater/Slashing".play("default",1,false)
	#while cast_amount>0:
		#SoundQueue.play("uid://b56n4bjbscnxr",1,0.7)
		#cast_amount-=1
		#fire_ball()
		#await delay(0.1)
		#if cast_amount==0:
			#normalize()
		
	fire_ball()
	SoundQueue.play("uid://b56n4bjbscnxr",1,0.7)
	await delay(0.1)
	normalize()

## Cast fireball
func fire_ball():
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO or true:
		dir = Vector2.RIGHT.rotated(rotater.rotation)
	var newf = spawn_thing(f_res,false)
	var fs = newf.get_node("SuperFireballScript")
	if level<3:
		fs.connected.connect(fhit.bind(newf))
	fs.level=level
	ball.get_parent().add_child(newf)
	newf.set_velocity(dir * 500)
	if level==99:
		newf.set_velocity(dir * 650)

## Update attributes based off level
func level_up():
	if level >= 3:
		return
	SoundQueue.play("res://Sounds/chiptune-fx-level-up_G_minor.wav", 0.9, 1)
	HitstopManager.set_histop(0.65)
	%BigBoom.emitting=true
	%LevelUp_Popup.emitting = true
	%LevelUp_UI.emitting = true
	level += 1
	if %LV:
		if level <= 3:
			%LV.text = "LV." + str(int(level))
		#if level == 2:
			#%LV.text = "LV." + str(level) ## ★ +3 originally to make Lv.4
		#if level == 3:
			#%LV.text = "LV." + str(level) ## ★ +47 originally to make Lv.50
		#if level == 4:
			#%LevelUp_Popup.amount=20
			#%LevelUp_Popup.gravity = Vector2(0.0,-300)
			#%LV.text = "LV." + str(level+95) ## ★ +95 to make Lv.99
			#%LV.label_settings.font_color = Color(1.0, 0.721, 0.38, 1.0) ## ★ This makes the Level Label golden and %Sparkles2 is localized within the UI too.
			#%LV.label_settings.outline_color = Color(0.78, 0.441, 0.078, 1.0)
	if level == 2:
		meter_manager.clear_meter()
		sc.set_base_stat("WeaponHolder.scale", Vector2(1.35, 1.35))
		sc.set_base_stat("HitboxDamager.damage", 6)
		sc.set_base_stat("HitboxDamager.crit_chance", 0.065)
		sc.set_base_stat("Ball.bounce_speed_boost", 380)
		sc.set_base_stat("Rotater.bounce_spin_boost", 6.4)
		sc.set_base_stat("Rotater.rotation_rate", 3.5)
		$GainHit.multiplier = 4 * level_scaler()
		if $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon":
			$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon".visible = false
		if $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/WeaponMid":
			$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/WeaponMid".visible = true
		$GainHurt.multiplier = level_scaler() * 4
	if level == 3:
		SoundQueue.play("res://Balls/Fighters/Hiro/SuperHiro/wet-power-up-swoosh.wav")
		%GainHurt.enabled=false
		meter_manager.clear_meter()
		sc.set_base_stat("WeaponHolder.scale", Vector2(1.85, 1.85))
		sc.set_base_stat("HitboxDamager.damage", 10)
		sc.set_base_stat("HitboxDamager.crit_chance", 0.12)
		sc.set_base_stat("HitboxDamager.self_knockback", 400)
		sc.set_base_stat("HitboxDamager.self_knockback", 0.0)
		sc.set_base_stat("Ball.bounce_speed_boost", 420)
		sc.set_base_stat("Rotater.bounce_spin_boost", 9)
		sc.set_base_stat("Rotater.rotation_rate", 2.2)
		sc.set_base_stat("Rotater.normalizer_rate", 10.6)
		sc.set_base_stat("ClashBouncer.cleave", true)
		sc.set_base_stat("Mood.trigger_chance", 0.3)
		if $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/WeaponMid":
			$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/WeaponMid".visible = false
		if $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/WeaponMax":
			$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/WeaponMax".visible = true

func hit_process(data:Dictionary):
	if level<99:
		return
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var id = data["ID"]
	var crit = data["CRIT"]
	
	if id=="EnergyOverlay" and attacker==ball and !victim.is_in_group("AntiInteract"):
		var val=1
		StatusEffectManager.set_effect(ball,victim,"BURNING",val)
		StatusEffectManager.set_effect(ball,victim,"CHILLED",val)
		StatusEffectManager.set_effect(ball,victim,"ELECTRO",val)
		

func max_level():
	
	sc.set_base_stat("WeaponHolder.scale", Vector2(2, 2))
	SoundQueue.play("res://Balls/Fighters/Hiro/SuperHiro/super_levelup.wav", 1, 1)
	HitstopManager.set_histop(0.85)
	%BigBoom.emitting=true
	%MAXLevelUp_Popup.emitting = true
	%MAXLevelUp_Popup_UI.emitting = true
	
	%GainHit.multiplier=7.5
	%Autogain.enabled=true
	%Looper.active=false
	#sc.set_base_stat("Ball.velocity",760)
	sc.set_base_stat("Ball.bounce_speed_boost",600)
	sc.set_base_stat("Rotater.bounce_spin_boost",10.5)
	sc.set_base_stat("ClashBouncer.ignore_clash", true)
	#sc.set_base_stat("HitboxDamager.hitstop_scale",0.1)
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/HitboxDamager".hurt_sfx="res://Balls/Fighters/Hiro/SuperHiro/color-bass-stab-2_146bpm_B.wav"
			
	ball.add_to_group("AntiElectrocuted")
	ball.add_to_group("AntiBurn")
	ball.add_to_group("AntiFreeze")
	ball.add_to_group("AntiChill")
	ball.add_to_group("AntiToxic")
	ball.add_to_group("AntiStinky")
	ball.add_to_group("AntiSpooked")
	ball.add_to_group("AntiStunned") ## Yeah.
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/WeaponMax/InsideMax2".modulate = Color(18.892, 18.892, 18.892, 1.0)
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/WeaponMax/InsideMax".visible = true
	%SuperTrail.emitting=true
	%Sparkles2.emitting=true
	sc.set_base_stat("HitboxDamager.damage",10)
	sc.set_base_stat("EnergyHitbox.active",true)
	
