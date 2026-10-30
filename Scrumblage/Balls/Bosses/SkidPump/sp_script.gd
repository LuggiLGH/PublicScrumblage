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
	preload("uid://bnu0cwe444oob")
	
	]

var global_timer = 0

func _ready():
	super()
	%Looper.trigger.connect(charge)
	%CandyLoop.trigger.connect(throw_candy)
	%HealthManager.zero_health.connect(unpossess)
	await get_tree().process_frame
	await get_tree().process_frame
	$"../Visuals/HealthLabel".visible=false
	
	sc.set_base_stat("HitProcessor.immune",true)
	
	
func throw_candy():
	if possessed:return
	var count:float=0
	for i in get_tree().get_nodes_in_group("Main"):
		if i.team==1:
			
			count+=clampf(i.stat_controller.get_stat("HealthManager.health")/100.0,0,1)
			count+=EventManager.extra_lives.get(i,0)
		
	var scaler = clampf(count/5.0,0,1)

	%CandyLoop.delay_time = 8 + 4* pow(scaler,0.7)
	
	var candy = spawn_thing(CANDY)
	candy.set_velocity(Global.get_random_direction()*900)

	
var summoned_count=0

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:return
	if wonned:return
	
	var decrease_rate = 5 if summoned_count>0 else 1
	for i in summon_list:
		if i.name!="DexterBall":
			decrease_rate=min(decrease_rate,1)
		elif i.stat_controller.get_stat("HealthManager.health") >0:
			decrease_rate=min(decrease_rate,1)
			
			
	time-=delta * decrease_rate
	
	if summoned_count<5:
		if time<=maxtime*1/5.0:
			%Icon5.visible=false
			%Icon6.visible=true
			%Name5.visible=false
			%Name6.visible=true
			%Description5.visible=false
			%Description6.visible=true
			
			jumpscare()
			summoned_count=5
			var aspen=spawn_thing(spawn_order[4])
			aspen.global_position = Global.center
			summon_list.append(aspen)
			aspen.tree_exiting.connect(guy_died.bind(aspen))
			%Healthbar1.health_manager = aspen.get_node("HealthManager")
			%Healthbar1._ready()
			
	if summoned_count<4:
		if time<=maxtime*2/5.0:
			%Icon4.visible=false
			%Icon5.visible=true
			%Name4.visible=false
			%Name5.visible=true
			%Description4.visible=false
			%Description5.visible=true
			
			jumpscare()
			summoned_count=4
			var bob=spawn_thing(spawn_order[3])
			bob.global_position = Global.center
			summon_list.append(bob)
			bob.tree_exiting.connect(guy_died.bind(bob))
			%Healthbar2.health_manager = bob.get_node("HealthManager")
			%Healthbar2._ready()
			
	if summoned_count<3:
		if time<=maxtime*3/5.0:
			%Icon3.visible=false
			%Icon4.visible=true
			%Name3.visible=false
			%Name4.visible=true
			%Description3.visible=false
			%Description4.visible=true
			
			jumpscare()
			summoned_count=3
			var dex=spawn_thing(spawn_order[2])
			dex.global_position = Global.center
			summon_list.append(dex)
			dex.tree_exiting.connect(guy_died.bind(dex))
			%Healthbar3.health_manager = dex.get_node("HealthManager")
			%Healthbar3._ready()
			
			
	if summoned_count<2:
		if time<=maxtime*4/5.0:
			%Icon2.visible=false
			%Icon3.visible=true
			%Name2.visible=false
			%Name3.visible=true
			%Description2.visible=false
			%Description3.visible=true
			
			jumpscare()
			summoned_count=2
			var eyes=spawn_thing(spawn_order[1])
			eyes.global_position = Global.center
			summon_list.append(eyes)
			eyes.tree_exiting.connect(guy_died.bind(eyes))
			%Healthbar4.health_manager = eyes.get_node("HealthManager")
			%Healthbar4._ready()
			
	if summoned_count<1:
		if time<=maxtime-5:
			%Icon1.visible=false
			%Icon2.visible=true
			%Name.visible=false
			%Name2.visible=true
			$"../StatsUI/BossDisplay/Box/DescriptionBox/Description".visible=false
			%Description2.visible=true
			
			summoned_count=1
			jumpscare()
			var moloch=spawn_thing(spawn_order[3])
			moloch.global_position = Global.center
			summon_list.append(moloch)
			moloch.tree_exiting.connect(guy_died.bind(moloch))
			%Healthbar5.health_manager = moloch.get_node("HealthManager")
			%Healthbar5._ready()
	
	if !possessed:
		if summoned_count==5 and summon_list.size()==1:
			if summon_list[0].stat_controller.get_stat("HealthManager.health") == 0:
				EventManager.won.emit()
				summon_list[0].queue_free()
				wonned=true
				MusicManager.stop_music()
		
		return
	
	
	if charging:
		sc.set_base_stat("ContactDamager.contact_damage",1+int(charge_dmg*pow(ball.get_velocity().length()/charge_velo,0.5)))
		sc.set_base_stat("ContactDamager.knockback",max(1,charge_knockback*pow(ball.get_velocity().length()/charge_velo,1.2)))
		
		charge_time+=delta
		if ball.get_velocity().length()<200 and charge_time>0.15 or charge_time > 2:
			uncharge()
var wonned=false
func jumpscare():
	for i in get_tree().get_nodes_in_group("Main"):
		if i.team!=ball.team:
			StatusEffectManager.set_effect(ball,i,"SPOOKED",2)
	SoundQueue.play("res://Balls/Bosses/SkidPump/OOGA BOOGA.mp3",1,1)
	#SoundQueue.play("res://Balls/Bosses/SkidPump/horror-scream_D_minor.wav",1,0.8)
	HitstopManager.set_histop(1)
	%JumpscarePlayer.play("Jumpscare")
	
func _process(delta: float) -> void:
	%Timebar.value = time/maxtime * 100

func guy_died(guy):
	summon_list.erase(guy)
	


signal charge_signal
var charge_dmg = 3
var charge_velo = 1200
var charge_knockback = 200
var charge_time:float=0.0
var charging=false
var possessed:bool=false

func possess():
	%TeamColor2.visible=false
	SoundQueue.play("res://Balls/Bosses/SkidPump/Moloch/chuckle_growl.wav")
	EventManager.special_move(ball,null,"")
	$"../Visuals/HealthLabel".visible=true
	$"../Visuals/Default".set_visual("Possessed")
	ball.remove_from_group("Invisible")
	$"../Visuals/Hurt".set_visual("Possessed")
	%Healthbar5.health_manager = %HealthManager
	%Healthbar5._ready()
	possessed=true
	ball.set_collision_layer_value(6,true)
	ball.set_collision_layer_value(7,true)
	
	sc.set_base_stat("HitProcessor.immune",false)
	
func unpossess():
	if !possessed:return
	SoundQueue.play("res://Balls/Bosses/SkidPump/Moloch/tx81z-ghost-1.wav")
	%TeamColor2.visible=true
	$"../Visuals/Default".set_visual("Default")
	$"../Visuals/Hurt".set_visual("Default")
	EventManager.special_move(ball,null,"")
	ball.add_to_group("Invisible")
	$"../Visuals/HealthLabel".visible=false
	%MolochSpirit.emitting=true
	HitstopManager.set_histop(1)
	possessed=false
	sc.set_base_stat("HitProcessor.immune",true)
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
