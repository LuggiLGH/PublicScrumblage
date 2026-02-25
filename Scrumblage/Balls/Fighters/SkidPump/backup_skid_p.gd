extends BehaviourScript

var candy_list = []
var candy_res = preload("uid://tkc8pbh00p7g")
@onready var clash_bouncer = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/ClashBouncer"
@onready var skid_ball:BallBodyBase = $"../Splitted/SkidBall"
@onready var pump_ball:BallBodyBase = $"../Splitted/PumpBall"
var merged_timer:float=-1.0
var merge_cd=2.0
@onready var rotater = $"../Rotater"
var magnistrength:float=0.0
@onready var health_manager = $"../HealthManager"
var health:int=20
@onready var meter_manager = $"../MeterManager"

func _ready():
	super()
	EventManager._successfully_damaged_.connect(on_hit)
	
	pump_ball.set_team(ball.team)
	skid_ball.set_team(ball.team)
	pump_ball.data_transfer.connect(check_merge)
	skid_ball.data_transfer.connect(check_merge)
	
	pump_ball.get_node("PumpScript").partner=skid_ball
	skid_ball.get_node("SkidScript").partner=pump_ball
	
	pump_ball.tree_exiting.connect(clear_thing.bind("pump_ball"))
	skid_ball.tree_exiting.connect(clear_thing.bind("skid_ball"))
	
	health_manager.zero_health.connect(health_zeroed)
	health=health_manager.health
	
	pump_ball.get_node("PumpScript").collected.connect(gain_meter)
	skid_ball.get_node("SkidScript").collected.connect(gain_meter)

func gain_meter():
	meter_manager.gain_meter(5)

func clear_thing(property_name:String):
	set(property_name, null)
	
func check_merge(data):
	var id = data["ID"]
	if id=="SP_TOUCH" and merged_timer>merge_cd:
		merge()
	return
	
func on_hit(data):
	var victim = data["VICTIM"]
	var attacker = data["ATTACKER"]
	var type = data["TYPE"]
	if ball == attacker:
		spawn_candy(victim)
	

@onready var s_health_manager = $"../Splitted/SkidBall/HealthManager"
@onready var p_health_manager = $"../Splitted/PumpBall/HealthManager"

func health_zeroed():
	if merged_timer==-1:
		split()

func merge():
	skid_ball.stat_controller.set_base_stat("HitProcessor.Immune",true)
	pump_ball.stat_controller.set_base_stat("HitProcessor.Immune",true)
	health_manager.set_health(health)
	merged_timer=-1.0
	var combined_health:float =s_health_manager.health+p_health_manager.health
	s_health_manager.set_health(ceil(combined_health/2.0))
	p_health_manager.set_health(ceil(combined_health/2.0))
	
	#
	skid_ball.visible=false
	pump_ball.visible=false
	skid_ball.stat_controller.set_base_stat("Global.Enabled",false)
	pump_ball.stat_controller.set_base_stat("Global.Enabled",false)
	
	ball.freeze_physics=false
	ball.stat_controller.set_base_stat("Ball.freeze",false)
	ball.stat_controller.set_base_stat("Ball.collision_disabled",false)
	ball.stat_controller.set_base_stat("Hitbox.collision_disabled",false)
	ball.visible=true
	
	ball.global_position=(skid_ball.global_position+pump_ball.global_position)/2.0
	
	await get_tree().physics_frame
	
	ball.set_velocity((skid_ball.get_velocity()+pump_ball.get_velocity())/2.0)
	
	rotater.spin_bounce_boost()
	

	
func split():
	
	
	merged_timer=0.0
	skid_ball.visible=true
	pump_ball.visible=true
	skid_ball.global_position=ball.global_position
	pump_ball.global_position=ball.global_position
	
	skid_ball.stat_controller.set_base_stat("Global.Enabled",true)
	pump_ball.stat_controller.set_base_stat("Global.Enabled",true)
	ball.freeze_physics=true
	ball.stat_controller.set_base_stat("Ball.freeze",true)
	ball.stat_controller.set_base_stat("Ball.collision_disabled",true)
	ball.stat_controller.set_base_stat("Hitbox.collision_disabled",true)
	ball.visible=false
	
	
	await get_tree().physics_frame
	skid_ball.set_velocity(Global.get_random_direction())
	pump_ball.set_velocity(Global.get_random_direction())
	
	skid_ball.stat_controller.set_base_stat("HitProcessor.Immune",false)
	pump_ball.stat_controller.set_base_stat("HitProcessor.Immune",false)
	

func spawn_candy(victim:BallBodyBase):
	var clone:BallBodyBase = candy_res.instantiate()
	clone.global_position=victim.global_position
	
	clone.set_team(ball.team)
	candy_list.append(clone)
	clone.tree_exiting.connect(remove_clone.bind(clone))
	var dir = ball.global_position.direction_to(victim.global_position)
	dir = (Global.get_random_direction()+dir*3).normalized()
	clone.prefreeze_l_velocity=1400*dir
	clone.hitstop_effect(ball.freezed)
	ball.get_parent().call_deferred("add_child",clone)
		
func remove_clone(thing:BallBodyBase):
	candy_list.erase(thing)

func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	if merged_timer!=-1.0:
		merged_timer+=delta
		
		
		if skid_ball==null or pump_ball==null:
			return
		if merged_timer>merge_cd:
			magnistrength+=0.0009
			
			var s_to_p = skid_ball.global_position.direction_to(pump_ball.global_position)
			var lerped_angle= lerp_angle(skid_ball.get_velocity().normalized().angle(),s_to_p.angle(),magnistrength)
			var lerped_angle_2= lerp_angle(pump_ball.get_velocity().normalized().angle(),(-s_to_p).angle(),magnistrength)
			
			skid_ball.set_velocity(Vector2.from_angle(lerped_angle) * skid_ball.get_velocity().length())
			pump_ball.set_velocity(Vector2.from_angle(lerped_angle_2) * pump_ball.get_velocity().length())
