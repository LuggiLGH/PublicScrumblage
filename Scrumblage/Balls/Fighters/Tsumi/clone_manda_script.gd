extends Node
@export var ball :BallBodyBase
@onready var meter_manager:MeterManager = $"../MeterManager"
@onready var health_manager = $"../HealthManager"
@export var fist_ball:BallBodyBase
@onready var rotater = $"..$Rotater"

var stat_controller:StatController

var stacks:int=3
var fist_active=false
var distance_check=false

var magnistrength = 0.01

func _enter_tree():
	ball.team_setted.connect(align_team)
	
func _ready():
	meter_manager.meter_full.connect(fist)
	stat_controller=ball.stat_controller
	$"../FistBall/FistBall/WeaponHitbox".ignore_list.append(ball)
	preset()
	await get_tree().process_frame
	deactivate_fist()

#
	#stat_controller.stat_changed.connect(check)
#func check(stat_name,new_val):
	#match stat_name:
		#"Global.enabled":
			#fist_ball.visible=fist_active and new_val
				#

func align_team(tname):
	fist_ball.set_team(tname)

	

func fist():
	if fist_check==false:
		activate_fist()
		
var fist_check=false

func preset():
	fist_ball.global_position=ball.global_position
	fist_ball.visible=true
	fist_active=true
	fist_check=true
	fist_ball.set_deferred("freeze",false)
	
	
	fist_ball.stat_controller.set_base_stat("Hitbox.collision_disabled",false)
	stat_controller.set_base_stat("Hitbox.collision_disabled",true)
	
	stat_controller.set_base_stat("Rotater.visible",false)
	
	$"../FistBall/FistBall/Visuals/Default".visible=true

func activate_fist():
	fist_check=true
	var velo=420.0+stacks*15
	
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT.rotated(rotater.rotation)
	
	await STimer.delay(0.25)
	fist_active=true
	if !Global.can_act(ball):
		deactivate_fist()
	fist_ball.visible=true
	
	fist_ball.global_position = ball.global_position
	fist_ball.freeze = false
	fist_ball.set_velocity(dir * velo)
	
	fist_ball.stat_controller.set_base_stat("Hitbox.collision_disabled",false)
	stat_controller.set_base_stat("Hitbox.collision_disabled",true)
	
	stat_controller.set_base_stat("Rotater.visible",false)
	$"../FistBall/FistBall/Visuals/Default".visible=true
	
	distance_check=false
	
	
	while fist_ball.global_position.distance_to(ball.global_position) <= 65.0:
		await get_tree().process_frame
	distance_check=true
	
	#$"../FistBall/FistBall".set_collision_layer_value(5,true)
	#$"../FistBall/FistBall".set_collision_mask_value(5,true)
	
	
	
	
func deactivate_fist():
	magnistrength=0.01
	fist_active=false
	fist_check=false
	#$"../ContactDamager".enabled=false
	var dir = ball.global_position.direction_to(fist_ball.global_position)
	
	fist_ball.set_deferred("freeze",true)
	fist_ball.set_deferred("global_position",Vector2(9999,9999))
	#fist_ball.visible=false
	fist_active=false
	fist_ball.set_velocity(Vector2(0,1))

	fist_ball.stat_controller.set_base_stat("Hitbox.collision_disabled",true)
	stat_controller.set_base_stat("Rotater.visible",true)
	$"../Rotater".rotation=dir.angle()
	
	
	stat_controller.set_base_stat("Hitbox.collision_disabled",false)
	meter_manager.clear_meter()
	
	
	
func _physics_process(delta):
	if ball.freezed:
		return
	if fist_active:
		if meter_manager.meter>0.0:
			meter_manager.lose_meter(0.7)
		else:
			var bodies = $"../FistBall/FistBall/WeaponHitbox".get_overlapping_bodies()
			if bodies.has(ball):
				deactivate_fist()
			magnistrength+=0.002
			var dir_to_mand = fist_ball.global_position.direction_to(ball.global_position)
			var lerped_angle= lerp_angle(fist_ball.get_velocity().normalized().angle(),dir_to_mand.angle(),magnistrength)
			
			fist_ball.set_velocity(Vector2.from_angle(lerped_angle) * fist_ball.get_velocity().length())
	
	else:
		meter_manager.gain_meter(25*delta) 
		fist_ball.visible=false
		fist_ball.global_position = ball.global_position
	
	
