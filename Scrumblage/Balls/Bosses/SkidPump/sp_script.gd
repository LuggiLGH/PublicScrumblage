extends BehaviourScript

var summon_list=[]
const CANDY = preload("uid://bo3ava7xg43lh")
var maxtime = 150
var time = maxtime
# Every 30 seconds, spawn a boss in
var spawn_order=[
	preload("uid://c0l4nyu6jiu2j"),
	preload("res://Balls/Bosses/SkidPump/Eyes/ball_eyes.tscn"),
	preload("res://Balls/Bosses/SkidPump/Dexter/ball_dexter.tscn"),
	preload("res://Balls/Bosses/SkidPump/Bob/ball_bob.tscn"),
	]

var global_timer = 0

func _ready():
	super()
	%Looper.trigger.connect(charge)
	%CandyLoop.trigger.connect(throw_candy)
	%HealthManager.zero_health.connect(unpossess)
	await delay(0.1)
	$"../StatsUI/BossDisplay/Box/BattleBar/Healthbar".disconnect_health_manager()

	
func throw_candy():
	if possessed:return
	var candy = spawn_thing(CANDY)
	candy.set_velocity(Global.get_random_direction()*900)

	
var summoned_count=0

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:return
	time-=delta
	if summoned_count<3:
		if time<=maxtime*3/5.0:
			summoned_count=3
			var eyes=spawn_thing(spawn_order[2])
			%Healthbar3.health_manager = eyes.get_node("HealthManager")
			%Healthbar3._ready()
			
			
	if summoned_count<2:
		if time<=maxtime*4/5.0:
			summoned_count=2
			var eyes=spawn_thing(spawn_order[1])
			%Healthbar4.health_manager = eyes.get_node("HealthManager")
			%Healthbar4._ready()
			
	if summoned_count<1:
		if time<=maxtime-5:
			summoned_count=1
			var moloch=spawn_thing(spawn_order[3])
			%Healthbar5.health_manager = moloch.get_node("HealthManager")
			%Healthbar5._ready()
	
	if !possessed:
		return
	
	if charging:
		sc.set_base_stat("ContactDamager.contact_damage",1+int(charge_dmg*pow(ball.get_velocity().length()/charge_velo,0.5)))
		sc.set_base_stat("ContactDamager.knockback",max(1,charge_knockback*pow(ball.get_velocity().length()/charge_velo,1.2)))
		
		sc.set_base_stat("ContactDamager.crit_chance",lerpf(0.2,crit_rate,pow(ball.get_velocity().length()/charge_velo,1.2)))
		
		charge_time+=delta
		if ball.get_velocity().length()<200 and charge_time>0.15 or charge_time > 2:
			uncharge()
	
	
	
func _process(delta: float) -> void:
	%Timebar.value = time/maxtime * 100



signal charge_signal
var charge_dmg = 3
var charge_velo = 1500
var charge_knockback = 600
var crit_rate = 0.01
var charge_time:float=0.0
var charging=false
var possessed:bool=false

func possess():
	$"../Visuals/Default".set_visual("Possessed")
	$"../Visuals/Hurt".set_visual("Possessed")
	
	%Healthbar5.health_manager = %HealthManager
	%Healthbar5._ready()
	
	possessed=true
	ball.set_collision_layer_value(6,true)
	ball.set_collision_layer_value(7,true)
	
func unpossess():
	%MolochSpirit.emitting=true
	$"../Visuals/Default".set_visual("Default")
	$"../Visuals/Hurt".set_visual("Default")
	HitstopManager.set_histop(1)
	possessed=false
	%HitProcessor.immune=true
	ball.set_collision_layer_value(6,false)
	ball.set_collision_layer_value(7,false)
	sc.set_base_stat("ContactDamager.enabled",false)
	uncharge()
	

func charge():
	if possessed==false:return
	charge_time=0.0
	charge_signal.emit()
	charging=true
	sc.set_base_stat("Ball.mass",9)
	sc.set_base_stat("Ball.bounce_speed_boost",0)
	sc.set_base_stat("Ball.normalizer_speed_down",50)
	sc.set_base_stat("ContactDamager.enabled",true)
	sc.set_base_stat("Ball.velocity",0)
	var dir = Global.dir_closest_ball(ball)
	sc.set_base_stat("HitProcessor.knockback_scale",0.0)
	await get_tree().physics_frame
	ball.set_velocity(dir*(charge_velo + 500*(1.0-%HealthManager.health_scale())))
	
var charge_slowdown=40

func uncharge():
	charging=false
	sc.set_base_stat("Ball.mass",1)
	sc.set_base_stat("ContactDamager.enabled",false)
	sc.set_base_stat("Ball.normalizer_speed_down",20)
	sc.set_base_stat("HitProcessor.knockback_scale",0.2)
	sc.set_base_stat("Ball.velocity",750)
	
	sc.set_base_stat("Ball.bounce_speed_boost",400)
	sc.set_base_stat("HitProcessor.immune",false)
