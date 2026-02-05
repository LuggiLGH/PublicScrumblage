extends Node
@onready var health_manager = $"../HealthManager"
@onready var ball = $".."
@onready var grapple_transform = $"../Rotater/GrappleTransform"
@onready var rotater = $"../Rotater"
var stat_controller:StatController
@onready var aggressive = $"../Aggressive"
@onready var danger_zone = $"../DangerZone"
@onready var counter_arms = $"../CounterArms"
@onready var meter_manager = $"../MeterManager"

var fb_dmg=1
var grappling:BallBodyBase=null
var countering=false

func _ready():
	counter_arms.visible=false
	EventManager._successfully_damaged_.connect(hit_process)
	health_manager.health_changed.connect(update_scale)
	ball.bounce_wall.connect(slam_check)
	stat_controller=ball.stat_controller
	ball.tree_exiting.connect(free_grabbed)

var target_cooldown:float=rand_val()
var cooldown:float=0.0

func rand_val():
	return 2.5+6.0*randf()

func _physics_process(delta):
	if ball.freezed:
		return
	if countering or grappling!=null:
		return
	cooldown+=delta
	if cooldown>target_cooldown and countering==false:
		counter()
	
func counter():
	if !Global.can_act(ball):
		return
	
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
	ball.set_velocity(dir*(ball.get_velocity().length()+45))
	
	meter_manager.gain_meter(20)
	countering=true
	stat_controller.add_modifier("Ball.linear_velocity",1,0.35,"VeeCountering")
	counter_arms.visible=true
	stat_controller.set_base_stat("HitProcessor.damage_scale",0.35)
	await get_tree().create_timer(1.2).timeout
	stat_controller.set_base_stat("HitProcessor.damage_scale",1)
	counter_arms.visible=false
	countering=false
	stat_controller.remove_modifier("VeeCountering")
	cooldown=0.0
	target_cooldown=rand_val()


func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if health_manager.health>0:
		if attacker==ball:
			var bu = StatusEffectManager.create_effect(victim,"BURNING")
			bu.burn(victim,fb_dmg)
			#if countering and attacker.group=="Main":
				#if danger_zone.get_overlapping_bodies().has(victim):
					#grapple(victim)
		
		if victim==ball and countering:
			if attacker is BallBodyBase:
				for thing in danger_zone.get_overlapping_bodies():
					if thing.team==attacker.team and thing.group=="Main":
						grapple(thing)
						return

func grapple(victim):
	if grappling!=null:
		return
	grappling=victim
	grappling.tree_exiting.connect(clear_grapple)
	var b_state_controller:StatController=victim.stat_controller
	b_state_controller.add_modifier("Global.Enabled",0,false,"VeeGrapple")
	grapple_transform.remote_path=victim.get_path()
	var dir = ball.global_position.direction_to(victim.global_position)
	rotater.rotation=dir.angle()
	rotater.angular_velocity=25
	stat_controller.set_base_stat("HitProcessor.immune",true)
	stat_controller.set_base_stat("ContactDamager.enabled",false)
	stat_controller.set_base_stat("Ball.gravity_scale",1.65)
	stat_controller.set_base_stat("Mood.disabled",true)
	
	await get_tree().physics_frame
	var jump_dir = (ball.get_velocity().normalized()+Vector2.UP)/2.0
	ball.set_velocity(jump_dir*ball.get_velocity()+Vector2.UP*(750+500*(meter_manager.meter/100.0)))
	
func free_grabbed():
	if grappling!=null:
		grapple_transform.remote_path=NodePath()
		grappling.stat_controller.remove_modifier("VeeGrapple")

func slam_check(wall):
	if wall.name=="Ground" and grappling!=null:
		grappling.tree_exiting.disconnect(clear_grapple)
		
		var dir = ball.global_position.direction_to(grappling.global_position)
		free_grabbed()
		
		var data_dict={"DAMAGE":5+int(10*pow(meter_manager.meter/100.0,1.5)),
		"ATTACKER":ball,
		"VICTIM":grappling,
		"KNOCKBACK":1200,
		"DIRECTION":dir,
		"SELF_KNOCKBACK":ball.get_velocity().length(),
		"CRIT_CHANCE":1.0,
		"CRIT_MULTIPLIER":2,
		"TYPE":"EXPLOSION"}
		
		var bu = StatusEffectManager.create_effect(grappling,"BURNING")
		bu.burn(grappling,fb_dmg*2)
		EventManager.hit.emit(data_dict)
		
		clear_grapple()
		
func clear_grapple():
	stat_controller.set_base_stat("Ball.gravity_scale",0.0)
	grappling=null
	countering=false
	stat_controller.set_base_stat("Mood.disabled",false)
	await get_tree().physics_frame
	stat_controller.set_base_stat("ContactDamager.enabled",true)
	stat_controller.set_base_stat("HitProcessor.immune",false)
	meter_manager.clear_meter()


func update_scale(value):
	fb_dmg=int(1+5*health_scale())

func health_scale():
	return 1.0-(health_manager.health/100.0)
