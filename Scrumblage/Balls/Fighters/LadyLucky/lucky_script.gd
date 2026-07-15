## This is shooty's behaviour script
## Showcases basic projectile spawning and aiming mechanics

extends BehaviourScript
## Set up bullet resource
@onready var lucky_bullet: Line2D = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon/LuckyBullet"
@onready var marker_2d: Marker2D = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon/Marker2D"
@onready var spot_light: PointLight2D = $"../SpotLight"
var lady
## Set references to nodes
@onready var rotater: Rotater = $"../Rotater"
@onready var looper: Node = $Looper
@onready var meter_autogain: Node = $MeterAutogain
@onready var meter_manager: MeterManager = $"../MeterManager"
@onready var health_manager: HealthManager = $"../HealthManager"
var isDowned = false

@onready var heart_pops: GPUParticles2D = $"../heartPops"
@onready var flash: GPUParticles2D = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon/flash"




## In our ready, connect to our looper
## It's looping trigger causes us to shoot cyclically
## Meter autogain emits when meter is full
## Triggers level_up function
func _ready():
	super()
	looper.trigger.connect(shoot)
	health_manager.zero_health.connect(on_death)
	health_manager.health_changed.connect(revive)
	spot_light.empty.connect(lose_spotlight)

func on_death():
	if lady.behaviour_script.isDowned == true:
		ball.defeated.emit()
		lady.defeated.emit()
	if isDowned == true:
		return
	isDowned = true
	$"../Visuals/Default".set_visual("Downed")
	$"../Visuals/Hurt".set_visual("Downed")
	sc.add_modifier("ContactDamager.enabled",2,false,"DOWNED")
	
	sc.add_modifier("HitProcessor.immune",2,false,"DOWNED")
	sc.add_modifier("Hitbox.collision_disabled",2,true,"DOWNED")
	sc.add_modifier("BehaviourScript.behaviour_active",2,false,"DOWNED")
	sc.add_modifier("Rotater.bounce_spin_boost",1,0.1,"DOWNED")
	
	sc.add_modifier("Mood.disabled",2,true,"DOWNED")
	
	sc.add_modifier("Rotater.aiming",2,false,"DOWNED")
	sc.add_modifier("Rotater.rotation_rate",1,(0.1),"DOWNED")
	sc.add_modifier("Ball.velocity",1,0.1,"DOWNED")
	sc.add_modifier("Ball.bounce_speed_boost",1,0.0,"DOWNED")
	sc.add_modifier("Ball.normalizer_speed_down",2,50,"DOWNED")
	sc.add_modifier("HitProcessor.meter_scale",0,1,"DOWNED")
	ball.add_to_group("Invisible")
	lucky_bullet.lazer_active = false
	EventManager.shake.emit(1)
	if lady.behaviour_script.isDowned == true:
		EventManager.special_move(ball,null,"res://Sounds/death_boom.mp3")
	else:
		EventManager.special_move(ball,null,"res://Balls/Fighters/LadyLucky/cut-hit.wav")
	await HitstopManager.resume

func revive(newHealth):
	if isDowned == true and newHealth > 0:
		isDowned = false
		EventManager.special_move(ball,null,"res://Balls/Fighters/LadyLucky/reviveKiss.wav")
		sc.remove_modifier("DOWNED")
		ball.remove_from_group("Invisible")
		await HitstopManager.resume
		$"../Visuals/Default".set_visual("Default")
		$"../Visuals/Hurt".set_visual("Hurt")
		lady.behaviour_script.healthbar.tint_progress=Color("bda926ff")
		heart_pops.emitting = true
		sc.set_base_stat("Ball.velocity",900)
		sc.set_base_stat("HitProcessor.immune",true)
		await delay(1)
		lady.behaviour_script.healthbar.tint_progress=Color("00b88a")
		heart_pops.emitting = false
		sc.set_base_stat("Ball.velocity",650)
		sc.set_base_stat("HitProcessor.immune",false)

## Shoot aims at nearest enemy then shoots a bullet using spawn_thing
## If it's special, the bullet has different properties
func shoot():
	SoundQueue.play("res://Balls/Fighters/LadyLucky/luckyGun.wav",1,0.7)
	var dir =Vector2.RIGHT.rotated(rotater.rotation)
	sc.set_base_stat("Rotater.locked",true)
	lucky_bullet.lazer_active = true
	flash.emitting = true
	lucky_bullet.global_position = marker_2d.global_position
	lucky_bullet.global_rotation = marker_2d.global_rotation
	await delay(0.1)
	sc.set_base_stat("Rotater.locked",false)
	lucky_bullet.lazer_active = false

func hit_process(data:Dictionary):
	var attacker = data["ATTACKER"]
	var victim = data["VICTIM"]
	var critted = data["CRIT"]
	if attacker == ball:
		spot_light.clearStrength()
		if critted:
			StatusEffectManager.set_effect(ball,victim,"STUNNED",0.65)
			lady.behaviour_script.spotlightCombo += 1
			lady.behaviour_script.spotComboTimer = 100
			print("combo: " + str(lady.behaviour_script.spotlightCombo))
			if lady.behaviour_script.spotlightCombo > 1:
				if lady.behaviour_script.spotlightCombo < 5:
					var pitch = 1 + ((lady.behaviour_script.spotlightCombo-1) * 0.5)
					SoundQueue.play("res://Balls/Fighters/LadyLucky/brass-hit.wav",pitch,0.7)
				else:
					SoundQueue.play("res://Balls/Fighters/LadyLucky/mixed-brass-hit2.wav",1.0,0.7)
					lady.behaviour_script.spotlightCombo = 1
	elif attacker == lady:
		spot_light.addStrength(100)
		sc.set_base_stat("HitboxDamager.crit_chance",1)


func lose_spotlight():
	sc.set_base_stat("HitboxDamager.crit_chance",0)
	
func _process(_delta):
	lucky_bullet.crit_chance = spot_light.strengthRatio()
