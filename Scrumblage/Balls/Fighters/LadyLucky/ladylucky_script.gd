extends BehaviourScript
const BXTRA_LUCKY = preload("uid://dynicxtol1mta")
var lucky_health_manager:HealthManager
@onready var health_chaser: TextureProgressBar = $"../StatsUI/BallStatDisplay/BattleBar/Healthbar2/HealthChaser"
@onready var healthbar: TextureProgressBar = $"../StatsUI/BallStatDisplay/BattleBar/Healthbar2/Healthbar"
@onready var frailbar: TextureProgressBar = $"../StatsUI/BallStatDisplay/BattleBar/Healthbar2/Healthbar/Frail"
@onready var health_label: Label = $"../StatsUI/BallStatDisplay/BattleBar/Healthbar2/Healthbar/HealthLabel"
@onready var health_manager: HealthManager = $"../HealthManager"
@onready var spot_light: PointLight2D = $"../SpotLight"
var luckySpawned:bool = false
var lucky
var isDowned:bool = false
var spotlightCombo = 0
var spotComboTimer = 100

var smoochCooldown = 0
@onready var affectionate: Node2D = $"../Affectionate"
@onready var meter_manager: MeterManager = $"../MeterManager"

@onready var heart_pops: GPUParticles2D = $"../heartPops"


func _ready():
	EventManager.round_start.connect(spawn_lucky)
	super()
	health_manager.zero_health.connect(on_death)
	health_manager.health_changed.connect(revive)
	ball.bounce_ball.connect(smooch)
	spot_light.empty.connect(lose_spotlight)

func spawn_lucky():
	lucky = spawn_thing(BXTRA_LUCKY,true,false)
	luckySpawned = true
	lucky_health_manager = lucky.get_node("HealthManager")
	lucky_health_manager.health_changed.connect(health_changed)
	lucky_health_manager.health_setted.connect(health_setted)
	lucky.behaviour_script.lady = ball	
	affectionate.target = lucky
	lucky.get_node("Affectionate").target = ball

func smooch(smoochTarget):
	if meter_manager.meter != 100:
		return
	print("lady health " + str(ball.stat_controller.get_stat("HealthManager.health")))
	print("lucky health " + str(lucky.stat_controller.get_stat("HealthManager.health")))
	var smoochWho
	if smoochTarget == lucky:
		if ball.stat_controller.get_stat("HealthManager.health") > lucky.stat_controller.get_stat("HealthManager.health"):
			smoochWho = lucky
			$"../Visuals/Default".set_visual("Smoochy")
			$"../Visuals/Hurt".set_visual("Smoochy")
			lucky.get_node("Visuals/Default").set_visual("Blushy")
			lucky.get_node("Visuals/Hurt").set_visual("Blushy")
			print("healing lucky")
		else:
			smoochWho = ball
			lucky.get_node("Visuals/Default").set_visual("Smoochy")
			lucky.get_node("Visuals/Hurt").set_visual("Smoochy")
			$"../Visuals/Default".set_visual("Blushy")
			$"../Visuals/Hurt".set_visual("Blushy")
			print("healing lady")
		SoundQueue.play("res://Balls/Fighters/LadyLucky/kissHeal.wav",1,0.7)
		meter_manager.clear_meter()
		HitstopManager.set_histop(0.5)
		StatusEffectManager.set_effect(ball,smoochWho,"INSTAHEAL", 5)
		await HitstopManager.resume
		#spot_light.addStrength(100)
		#lucky.behaviour_script.spot_light.addStrength(100)
		$"../Visuals/Default".set_visual("Default")
		$"../Visuals/Hurt".set_visual("Hurt")
		lucky.get_node("Visuals/Default").set_visual("Default")
		lucky.get_node("Visuals/Hurt").set_visual("Hurt")

func revive(newHealth):
	if isDowned == true and newHealth > 0:
		EventManager.special_move(ball,null,"res://Balls/Fighters/LadyLucky/reviveKiss.wav")
		isDowned = false
		sc.remove_modifier("DOWNED")
		ball.remove_from_group("Invisible")
		await HitstopManager.resume
		$"../Visuals/Default".set_visual("Default")
		$"../Visuals/Hurt".set_visual("Hurt")
		heart_pops.emitting = true
		sc.set_base_stat("Ball.velocity",900)
		sc.set_base_stat("HitProcessor.immune",true)
		await delay(1)
		heart_pops.emitting = false
		sc.set_base_stat("Ball.velocity",650)
		sc.set_base_stat("HitProcessor.immune",false)

func on_death():
	if lucky.behaviour_script.isDowned == true:
		ball.defeated.emit()
		lucky.defeated.emit()
	if isDowned == true:
		return
	isDowned = true
	$"../Visuals/Default".set_visual("Downed")
	$"../Visuals/Hurt".set_visual("Downed")
	sc.add_modifier("ContactDamager.enabled",2,false,"DOWNED")
	
	sc.add_modifier("HitProcessor.immune",2,false,"DOWNED")
	sc.add_modifier("Hitbox.collision_disabled",2,true,"DOWNED")
	sc.add_modifier("Rotater.bounce_spin_boost",1,0.1,"DOWNED")
	
	sc.add_modifier("Mood.disabled",2,true,"DOWNED")
	
	sc.add_modifier("Rotater.aiming",2,false,"DOWNED")
	sc.add_modifier("Rotater.rotation_rate",1,(0.1),"DOWNED")
	sc.add_modifier("Ball.velocity",1,0.1,"DOWNED")
	sc.add_modifier("Ball.bounce_speed_boost",1,0.0,"DOWNED")
	sc.add_modifier("Ball.normalizer_speed_down",2,50,"DOWNED")
	sc.add_modifier("HitProcessor.meter_scale",0,1,"DOWNED")
	ball.add_to_group("Invisible")
	EventManager.shake.emit(1)
	if lucky.behaviour_script.isDowned == true:
		EventManager.special_move(ball,null,"res://Sounds/death_boom.mp3")
	else:
		EventManager.special_move(ball,null,"res://Balls/Fighters/LadyLucky/cut-hit.wav")
	await HitstopManager.resume

func health_setted():
	healthbar.max_value=lucky_health_manager.max_health
	frailbar.max_value=lucky_health_manager.max_health
	health_chaser.max_value=lucky_health_manager.max_health
	health_chaser.value=lucky_health_manager.max_health


func health_changed(health):
	healthbar.value=health
	var integer_health:int = health
	health_label.text=str(integer_health)

func hit_process(data:Dictionary):
	var attacker = data["ATTACKER"]
	var victim = data["VICTIM"]
	var critted = data["CRIT"]
	if attacker == ball:
		spot_light.clearStrength()
		if critted:
			StatusEffectManager.set_effect(ball,victim,"STUNNED",0.65)
			spotlightCombo += 1
			spotComboTimer = 100
			print("combo: " + str(spotlightCombo))
			if spotlightCombo > 1:
				if spotlightCombo < 5:
					var pitch = 1 + ((spotlightCombo-1) * 0.5)
					SoundQueue.play("res://Balls/Fighters/LadyLucky/brass-hit.wav",pitch,0.7)
				else:
					SoundQueue.play("res://Balls/Fighters/LadyLucky/mixed-brass-hit2.wav",1.0,0.7)
					spotlightCombo = 1
	elif attacker == lucky:
		spot_light.addStrength(100)
		sc.set_base_stat("HitboxDamager.crit_chance",1)

func _process(_delta):
	if luckySpawned == false:
		return
	health_chaser.value=max(healthbar.value,health_chaser.value-0.15)
	if spotComboTimer > 0:
		spotComboTimer -= _delta*20
	if spotComboTimer <= 0:
		spotlightCombo = 0
	#sc.set_base_stat("HitboxDamager.crit_chance",spot_light.strengthRatio())


func lose_spotlight():
	sc.set_base_stat("HitboxDamager.crit_chance",0)

func status_visual(callable_str,value):
	Callable(self,callable_str).call(value)
	
	

func purple_bar(value):
	if value == -1:
		frailbar.value=0.0
	else:
		frailbar.value=min(value,healthbar.value)
