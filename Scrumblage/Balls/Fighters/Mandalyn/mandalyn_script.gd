extends Node
@onready var ball = $".."
@onready var meter_manager:MeterManager = $"../MeterManager"
@onready var health_manager = $"../HealthManager"
@onready var fist_ball = $"../FistBall/FistBall"
@onready var rotater = $"../Rotater"

var stat_controller:StatController

var stacks:int=1
var fist_active=false
var distance_check=false

var magnistrength = 0.01

func _ready():
	meter_manager.meter_full.connect(fist)
	stat_controller=ball.stat_controller
	ball.team_setted.connect(align_team)
	EventManager._successfully_damaged_.connect(hit_increase)
	EventManager.critter.connect(crit_effect)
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

func crit_effect(critter:BallBodyBase):
	if critter==ball:
		increase_stack()
	
func hit_increase(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var type = data["TYPE"]
	if attacker==ball and type=="WEAPON" and fist_active==false:
		if victim.group!="Main":
			return
		increase_stack()
	if attacker==fist_ball:
		decrease_stack()

func increase_stack():
		
	#meter_manager.lose_meter(30)
	stacks+=1
	update_scale()
	$"../Rotater/WeaponHolder/WeaponHitbox/WeaponVisual/Weapon/Count".text=str(int(stacks))
	$"../FistBall/FistBall/Visuals/Default/Count".text=str(stacks)
	
func decrease_stack():
	return
	stacks=int(max(0,ceil(stacks-1)))
	update_scale()
	$"../Rotater/WeaponHolder/WeaponHitbox/WeaponVisual/Weapon/Count".text=str(int(stacks))
	$"../FistBall/FistBall/Visuals/Default/Count".text=str(stacks)
	
	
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
	#$"../FistBall/FistBall".set_collision_layer_value(5,false)
	#$"../FistBall/FistBall".set_collision_mask_value(5,false)
	#$"../ContactDamager".enabled=true
	update_scale()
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
	
func scale_val():
	return min(1.45,1+0.45*(stacks/12.5))

func update_scale():
	
	stat_controller.set_base_stat("HitboxDamager.damage",max(int(stacks),1))
	stat_controller.set_base_stat("Rotater.rotation_rate",3.0-1.5*(stacks/10.0))
	
	var velo=600.0+stacks*35
	fist_ball.stat_controller.set_base_stat("HitboxDamager.damage",max(int(stacks),1))
	fist_ball.stat_controller.set_base_stat("HitboxDamager.knockback",300+stacks*15)
	fist_ball.stat_controller.set_base_stat("Ball.velocity",velo)
	
	stat_controller.set_base_stat("FloatWeapon.scale",Vector2(0.46,0.46)*scale_val())
	
	fist_ball.stat_controller.set_base_stat("Visuals.scale",Vector2(1,1)*scale_val())
	fist_ball.stat_controller.set_base_stat("Hitbox.collision_scale",Vector2(1,1)*scale_val())
	
	
	stat_controller.set_base_stat("WeaponHolder.scale",Vector2(1,1)*scale_val())
	
	
func deactivate_fist():
	magnistrength=0.01
	update_scale()
	fist_active=false
	fist_check=false
	#$"../ContactDamager".enabled=false
	var dir = ball.global_position.direction_to(fist_ball.global_position)
	
	fist_ball.set_deferred("freeze",true)
	fist_ball.set_deferred("global_position",Vector2(9999,9999))
	#fist_ball.visible=false
	fist_active=false
	fist_ball.stat_controller.set_base_stat("Ball.velocity",0)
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
			meter_manager.lose_meter(0.6)
		else:
			var bodies = $"../FistBall/FistBall/WeaponHitbox".get_overlapping_bodies()
			if bodies.has(ball):
				deactivate_fist()
			magnistrength+=0.0005
			var dir_to_mand = fist_ball.global_position.direction_to(ball.global_position)
			var lerped_angle= lerp_angle(fist_ball.get_velocity().normalized().angle(),dir_to_mand.angle(),magnistrength)
			
			fist_ball.set_velocity(Vector2.from_angle(lerped_angle) * fist_ball.get_velocity().length())
	
	else:
		meter_manager.gain_meter(12.5*delta) 
		fist_ball.visible=false
		fist_ball.global_position = ball.global_position
	
	
