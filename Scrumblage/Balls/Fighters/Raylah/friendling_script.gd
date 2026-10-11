extends BehaviourScript

@onready var default: Node2D = $"../Visuals/Default"
@onready var after_imager: Node = $AfterImager
@onready var progress: TextureProgressBar = $"../Visuals/Default/Default/Progress"

var awoken := false
var b_scale: float = 0.01
var sleeping := true
var cd: float = 0.0
var grabbbbb := false

@export var thrown_velocity: float = 1300
@export var bounce_to_enemy: bool = false
@export var damage: float = 4
@export var crit: bool = false
@export var stun: bool = false
@export var cooldown := 8
@export var awake_bump: bool = false
@export var throw_mass: float = 0.5
@export var start_alive: bool = false


func _ready() -> void:
	super()
	if !get_tree():
		pass
	await get_tree().physics_frame
	ball.skin = ball.get_root_creator().skin
	#print("skin: ", ball.skin)
	print(ball.name)
	ball.set_skin.emit()
	if ball.skin == "Halloween":
		if ball.is_in_group("Friendling"):
			progress.texture_under = load("res://Balls/Fighters/Raylah/Halloween/Standard Friendling - Deactivated - Halloween.png")
			progress.texture_progress = load("res://Balls/Fighters/Raylah/Halloween/Standard Friendling - Deactivated - Halloween.png")
		else:
			progress.texture_under = load("res://Balls/Fighters/Raylah/Halloween/Mace - Deactivated - Halloween.png")
	elif ball.skin == "Filler":
		if ball.is_in_group("Friendling"):
			progress.texture_under = load("res://Balls/Fighters/Raylah/Filler/Standard Friendling - Deactivated - Sugar_Rush.png")
			progress.texture_progress = load("res://Balls/Fighters/Raylah/Filler/Standard Friendling - Deactivated - Sugar_Rush.png")
		else:
			progress.texture_under = load("res://Balls/Fighters/Raylah/Filler/Mace - Deactivated - Sugar_Rush.png")
	if start_alive:
		unsleep()
	else:
		sleep()
	cd = 0.0

	if ball and ball.bounce_ball.is_connected(bounce_awaken) == false:
		ball.bounce_ball.connect(bounce_awaken)


func bounce_awaken(_ball) -> void:
	if not awoken:
		return
	if _ball.team == ball.team and creator_script == _ball.behaviour_script.creator_script:
		#if not awake_bump:
			#sleep()

		_ball.behaviour_script.unsleep()
		_ball.behaviour_script.thrown()
		await get_tree().physics_frame
		if is_instance_valid(_ball):
			_ball.set_velocity(_ball.get_velocity().normalized() * thrown_velocity)
		await get_tree().physics_frame
		if is_instance_valid(_ball):
			_ball.set_velocity(_ball.get_velocity().normalized() * thrown_velocity)


func sleep() -> void:
	if not is_instance_valid(ball):
		return

	ball.bounce_sfx = ""
	after_imager.active = false
	default.set_visual("Default")
	sc.set_base_stat("Hitbox.active", false)
	sc.set_base_stat("Ball.ball_collide", false)
	sc.set_base_stat("Ball.normalizer_speed_down", 30)
	sc.set_base_stat("Ball.velocity", 200)
	sc.set_base_stat("Ball.mass", 2)

	ball.set_collision_mask_value(15, true)
	ball.set_collision_layer_value(15, true)
	ball.modulate = Color("7171714f")
	ball.z_index = -1

	awoken = false
	sleeping = true
	grabbbbb = false
	awoken_duration = 0.0

	cd = 0.0

	if start_alive:
		ball.queue_free()


func unsleep() -> void:
	if not is_instance_valid(ball):
		return

	ball.bounce_sfx = ""
	after_imager.active = false
	default.set_visual("Default")
	sc.set_base_stat("Ball.mass", 2)
	sc.set_base_stat("Ball.velocity", 50)
	sc.set_base_stat("Ball.ball_collide", true)
	sc.set_base_stat("Hitbox.active", false)

	ball.set_collision_mask_value(15, false)
	ball.set_collision_layer_value(15, false)
	ball.modulate = Color("ffffffff")
	ball.z_index = 0

	awoken = false
	sleeping = false
	grabbbbb = false


func hit_process(data: Dictionary) -> void:
	var attacker = data.get("ATTACKER")
	var victim = data.get("VICTIM")

	if not victim or victim.is_in_group("AntiInteract"):
		return

	if attacker == ball and not grabbbbb and awoken and stun:
		var stunval := 1.2
		StatusEffectManager.set_effect(ball, victim, "STUNNED", stunval)


func bounced() -> void:
	if bounce_to_enemy and awoken:
		await get_tree().physics_frame
		if is_instance_valid(ball):
			ball.set_velocity(Global.dir_closest_ball(ball, ball.get_velocity().normalized()) * 700)


func grabbed() -> void:
	if not is_instance_valid(ball):
		return

	ball.bounce_sfx = ""
	after_imager.active = false
	default.set_visual("Default")
	sc.set_base_stat("Ball.ball_collide", false)
	sc.set_base_stat("Hitbox.active", false)
	sc.set_base_stat("Ball.velocity", 50)
	sc.set_base_stat("Ball.mass", 2)

	ball.set_collision_mask_value(15, false)
	ball.set_collision_layer_value(15, false)
	ball.set_collision_layer_value(2, true)
	ball.modulate = Color("ffffffff")
	ball.z_index = 0

	awoken = false
	sleeping = false
	grabbbbb = true


func thrown() -> void:
	if not is_instance_valid(ball):
		return

	ball.bounce_sfx = "res://Sounds/heavy_bounce.wav"
	after_imager.active = true
	default.set_visual("Awaken")
	sc.set_base_stat("Ball.mass", throw_mass)
	sc.set_base_stat("Ball.velocity", 0)
	sc.set_base_stat("Hitbox.active", true)
	sc.set_base_stat("HitboxDamager.damage", damage)
	if bounce_to_enemy:
		sc.set_base_stat("Ball.wall_collide", true)

	sc.set_base_stat("Ball.ball_collide", false)
	awoken_duration = min(awoken_duration,max_buildup)
	awoken = true
	sleeping = false
	grabbbbb = false
	
	await delay(0.01)
	if awoken and is_instance_valid(ball):
		sc.set_base_stat("Ball.ball_collide", true)
		#if crit:
			#sc.set_base_stat("ContactDamager.crit_chance", 1)

var still_delay=0
@export var slowdornrate=7
var awoken_duration=0:
	set(val):
		awoken_duration=val
		sc.set_base_stat("Ball.normalizer_speed_down",lerpf(5,100,pow(clampf(awoken_duration/slowdornrate,0.0,1.0),1.45)))
		print(ball.normalizer_speed_down)
func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped or not is_instance_valid(ball):
		return
	
	var vel_len = ball.get_velocity().length()

	if awoken:
		var velocity_ratio := 0.0
		if thrown_velocity > 0:
			velocity_ratio = clamp(vel_len / thrown_velocity, 0.0, 1.0)
		sc.set_base_stat("HitboxDamager.damage", (damage * pow(velocity_ratio, 2)))

	if b_scale < 0.9 and not sleeping:
		b_scale = min(0.9, b_scale + delta * 7)
		sc.set_base_stat("Ball.ball_scale", b_scale)

	if is_instance_valid(progress):
		progress.value = 100.0 * cd / cooldown

	cd += delta

	if cd > cooldown and sleeping:
		unsleep()
		return
	
	if awoken and not grabbbbb:
		awoken_duration+=delta
	if awoken and not grabbbbb and vel_len < 500:
		still_delay+=delta
		if awoken_duration > max_buildup and still_delay>0.5:
			sleep()
	else:
		still_delay=0

var max_buildup=4
