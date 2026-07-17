extends BehaviourScript
@onready var default: Node2D = $"../Visuals/Default"
var awoken = false
var b_scale :float= 0.01
@export var thrown_velocity:float=1100
@export var bounce_to_enemy:bool=false
@export var damage:float=5
@export var crit:bool=false
@export var stun=false
var sleeping = true
@export var cooldown = 8
@export var awake_bump:bool=false

@onready var after_imager: Node = $AfterImager
@export var throw_mass:float =0.5
@export var start_alive:bool=false
var cd:float = 0.0

func _ready():
	super()
	if start_alive:
		unsleep()
	else:
		sleep()
	cd=0.0
	ball.bounce_ball.connect(bounce_awaken)

func bounce_awaken(_ball):
	
	if awoken==false:
		return
	if _ball.team==ball.team and creator_script == _ball.behaviour_script.creator_script:
		if !awake_bump:
			sleep()
		
		_ball.behaviour_script.unsleep()
		_ball.behaviour_script.thrown()
		await get_tree().physics_frame
		_ball.set_velocity(_ball.get_velocity().normalized()*thrown_velocity)
		await get_tree().physics_frame
		_ball.set_velocity(_ball.get_velocity().normalized()*thrown_velocity)
		

func sleep():
	ball.bounce_sfx=""
	after_imager.active=false
	sc.set_base_stat("Ball.mass",2)
	ball.set_collision_mask_value(15,true)
	ball.set_collision_layer_value(15,true)
	default.set_visual("Default")
	sc.set_base_stat("Hitbox.active",false)
	sc.set_base_stat("Ball.ball_collide",false)
	ball.modulate = Color("7171714f")
	awoken=false
	sleeping=true
	ball.z_index=-1
	
	cd=0.0
	sc.set_base_stat("Ball.normalizer_speed_down",30)
	sc.set_base_stat("Ball.velocity",200)
	if start_alive:
		ball.queue_free()

func unsleep():
	sc.set_base_stat("Ball.normalizer_speed_down",30)
	sc.set_base_stat("Ball.mass",2)
	ball.set_collision_mask_value(15,false)
	ball.set_collision_layer_value(15,false)
	sc.set_base_stat("Ball.velocity",50)
	sc.set_base_stat("Ball.ball_collide",true)
	ball.modulate = Color("ffffffff")
	sleeping=false
	ball.z_index=0
@onready var progress: TextureProgressBar = $"../Visuals/Default/Default/Progress"


func hit_process(data:Dictionary):
	var attacker = data["ATTACKER"]
	var victim = data["VICTIM"]
	if victim.is_in_group("AntiInteract"):
		return
	if attacker==ball and !grabbbbb:
		if awoken:
			var stunval = 0.35
			if stun:
				stunval+=0.85
			StatusEffectManager.set_effect(ball,victim,"STUNNED",stunval)
	
	
		

func bounced():
	if bounce_to_enemy and awoken:
		await get_tree().physics_frame
		ball.set_velocity(Global.dir_closest_ball(ball,ball.get_velocity().normalized())*700)
var grabbbbb=false

func grabbed():
	
	ball.bounce_sfx=""
	sc.set_base_stat("Ball.ball_collide",false)
	after_imager.active=false
	unsleep()
	grabbbbb=true
	ball.set_collision_layer_value(2,true)

func thrown():
	
	ball.bounce_sfx="res://Sounds/heavy_bounce.wav"
	default.set_visual("Awaken")
	grabbbbb=false
	awoken=true
	
	after_imager.active=true
	
	sc.set_base_stat("Ball.mass",throw_mass)
	sc.set_base_stat("Ball.normalizer_speed_down",20)
	sc.set_base_stat("Ball.velocity",0)
	if bounce_to_enemy:
		sc.set_base_stat("Ball.wall_collide",true)
	sc.set_base_stat("Hitbox.active",true)
	sc.set_base_stat("HitboxDamager.damage",damage)
	await delay(0.01)
	if awoken:
		sc.set_base_stat("Ball.ball_collide",true)
		if crit:
			sc.set_base_stat("ContactDamager.crit_chance",1)
		
var sleep_buildup = 0.0
func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	
	
	sc.set_base_stat("HitboxDamager.damage",int(damage*pow(ball.get_velocity().length()/thrown_velocity,0.5)))
			
	if b_scale<0.9:
		b_scale=min(0.9,b_scale+delta*7)
		sc.set_base_stat("Ball.ball_scale",b_scale)
	
	progress.value = 100 * cd/cooldown
	cd+=delta
	if cd > cooldown and sleeping==true:
		unsleep()
		return
	
	if awoken and !grabbbbb and ball.get_velocity().length()<400:
		sleep_buildup+=delta
		if sleep_buildup>0.75:
			sleep()
	else:
		sleep_buildup=0.0
