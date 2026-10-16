extends BehaviourScript

@onready var looper: Node = $Looper

var charging:bool=false

func _ready() -> void:
	super()
	looper.trigger.connect(charge)
	EventManager.critter.connect(crit_check)

func crit_check(vall):
	if vall==ball and charging:
		can_crit=false

var charge_time:float=0.0
var can_crit:bool=true


func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	%Looper.delay_time=3 - 2.65 * (1.0-%HealthManager.health_scale())
	sc.set_base_stat("Ball.ball_scale",1.5+0.35*(1.0-%HealthManager.health_scale()))
	if charging:
		sc.set_base_stat("ContactDamager.contact_damage",1+int(charge_dmg*pow(ball.get_velocity().length()/charge_velo,0.5)))
		sc.set_base_stat("ContactDamager.knockback",max(1,charge_knockback*pow(ball.get_velocity().length()/charge_velo,1.2)))
		if can_crit:
			sc.set_base_stat("ContactDamager.crit_chance",lerpf(0.2,crit_rate,pow(ball.get_velocity().length()/charge_velo,1.2)))
		else:
			sc.set_base_stat("ContactDamager.crit_chance",0)
		
		charge_time+=delta
		if ball.get_velocity().length()<200 and charge_time>0.15 or charge_time > 2:
			uncharge()

var boom_dmg = 8
var charge_dmg = 6
var charge_velo = 1600
var charge_knockback = 600
var crit_rate = 0.01


@onready var default: Node2D = $"../Visuals/Default"

signal charge_signal

func charge():
	if charging:
		return
	charge_time=0.0
	charge_signal.emit()
		
		
	charging=true
	default.set_visual("Charge")
	sc.set_base_stat("Ball.mass",9)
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
	default.set_visual("Default")
	sc.set_base_stat("Ball.mass",4)
	sc.set_base_stat("ContactDamager.enabled",false)
	sc.set_base_stat("Ball.normalizer_speed_down",30)
	sc.set_base_stat("HitProcessor.knockback_scale",0.2)
	sc.set_base_stat("Ball.velocity",120)
	
	sc.set_base_stat("Ball.bounce_speed_boost",150)
	sc.set_base_stat("HitProcessor.immune",false)
