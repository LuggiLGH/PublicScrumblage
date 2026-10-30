extends BehaviourScript

@onready var looper: Node = $Looper

var charging:bool=false

func _ready() -> void:
	super()
	looper.trigger.connect(charge)
	EventManager.critter.connect(crit_check)
	%HealthManager.zero_health.connect(possess)

func crit_check(vall):
	if vall==ball and charging:
		can_crit=false
var poss=false

func possess():
	if poss==true:return
	default.set_visual("Poss")
	SoundQueue.play("res://Balls/Bosses/SkidPump/Moloch/tx81z-ghost-1.wav")
	HitstopManager.set_histop(1)
	poss=true
	$"../Visuals/TeamColor".visible=false
	ball.add_to_group("Invisible")
	sc.set_base_stat("Ball.velocity",0)
	sc.set_base_stat("HitProcessor.immune",true)
	sc.set_base_stat("Ball.bounce_speed_boost",0)
	sc.set_base_stat("Ball.ball_collide",false)
	sc.set_base_stat("Ball.wall_collide",false)
	sc.set_base_stat("Ball.collision_disabled",true)
	sc.set_base_stat("Ball.freeze",true)
	uncharge()
	ball.z_index=1
	
var charge_time:float=0.0
var can_crit:bool=true


func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	
	if poss:
		ball.modulate.a = lerpf(ball.modulate.a,0.15,delta*0.8)
		ball.global_position = lerp(ball.global_position,ball.creator_ball.global_position,delta*0.65)
		if ball.modulate.a<0.16 and ball.global_position.distance_to(ball.creator_ball.global_position)<150:
			creator_script.possess()
			
			ball.queue_free()
		return
	%Looper.added_rand_time=2 - 1.5 * pow(1.0-%HealthManager.health_scale(),1.5)
	if charging:
		sc.set_base_stat("ContactDamager.contact_damage",1+int(charge_dmg*pow(ball.get_velocity().length()/charge_velo,0.5)))
		sc.set_base_stat("ContactDamager.knockback",max(1,charge_knockback*pow(ball.get_velocity().length()/charge_velo,1.2)))
		if can_crit:
			sc.set_base_stat("ContactDamager.crit_chance",lerpf(0.2,crit_rate,pow(ball.get_velocity().length()/charge_velo,1.2)))
		else:
			sc.set_base_stat("ContactDamager.crit_chance",0)
		
		charge_time+=delta
		if ball.get_velocity().length()<700 and charge_time>0.15:
			
			default.set_visual("Default")
		if ball.get_velocity().length()<200 and charge_time>0.15 or charge_time > 2:
			uncharge()

var boom_dmg = 8
var charge_dmg = 5
var charge_velo = 1500
var charge_knockback = 600
var crit_rate = 0.01


@onready var default: Node2D = $"../Visuals/Default"

signal charge_signal
var _last_roar=0
func charge():
	if poss:return
	#if charging:
		#return
	charge_time=0.0
	charge_signal.emit()
	
	if _last_roar+1000+1000*randf()<Time.get_ticks_msec():
		SoundQueue.play("res://Balls/Bosses/SkidPump/Moloch/wolf-roar-low-fx-with-growl.wav" if randf()>0.5 else "res://Balls/Bosses/SkidPump/Moloch/wolf-roar-low-fx-with-growl_2.wav",0.9-randf()*0.3,0.7+randf()*0.2)
		_last_roar=Time.get_ticks_msec()
	
	charging=true
	default.set_visual("Charge")
	sc.set_base_stat("Ball.mass",9)
	sc.set_base_stat("Ball.bounce_speed_boost",0)
	sc.set_base_stat("Ball.normalizer_speed_down",36.5)
	sc.set_base_stat("ContactDamager.enabled",true)
	sc.set_base_stat("Ball.velocity",0)
	var dir = Global.dir_closest_ball(ball)
	sc.set_base_stat("HitProcessor.knockback_scale",0.0)
	await get_tree().physics_frame
	ball.set_velocity(dir*(charge_velo + 500*(1.0-%HealthManager.health_scale())))
	
var charge_slowdown=40
func uncharge():
	
	charging=false
	sc.set_base_stat("Ball.mass",4)
	sc.set_base_stat("ContactDamager.enabled",false)
	sc.set_base_stat("Ball.normalizer_speed_down",30)
	sc.set_base_stat("HitProcessor.knockback_scale",0.2)
	sc.set_base_stat("Ball.velocity",120)
	
	sc.set_base_stat("Ball.bounce_speed_boost",150)
