extends RigidBody2D
class_name BallBodyBase
signal bounce
signal bounce_wall
signal bounce_ball
signal touch_weapon
var stat_controller:StatController
@export var enabled:bool=true
@export var ball_scale:float=1.0
@export var freeze_physics:bool=false
@export var groups:Array[String]=["Main"]
@export var velocity:float =650.0

var freezed=true
var prefreeze_l_velocity:Vector2
var prefreeze_a_velocity:float
var prefreeze_gravity:float

var team :int

@export var bounce_speed_boost :float = 350.0
@export var normalizer_rate:float = 20.0

@export var auto_cleave:bool=false
@export var bouncable:bool=true
@export var bounce_sfx:String="res://Sounds/chopwoodz-bounce.wav"

@export var dodge_rate:float = 0.0

@export_category("Boundaries")
@export var wall_collide:bool=true
@export var grav_ignore_ceiling:bool = true

signal hitstop
signal starter
signal got_hit
signal team_setted
signal pre_defeated
signal defeated
signal data_transfer
signal update_scale
signal set_dodge_rate

@onready var collision = get_node("CollisionShape2D")
var sc_r=preload("res://Balls/Components/stat_controller.tscn")

func set_wall_collide(truefalse):
	stat_controller.set_base_stat("Ball.wall_collide",truefalse)

func critted(ball):
	return
	if ball==self:
		set_velocity(get_velocity().normalized())

func _init():
	prefreeze_l_velocity=velocity*Vector2(randf()-0.5,randf()-0.5).normalized()
	var sc=sc_r.instantiate()
	add_child(sc)
	stat_controller=sc
	custom_integrator=true

func dodges(source_ball):
	if is_instance_valid(source_ball):
		if dodge_rate>randf() and source_ball.team!=team:
			dodge_effect()
			return true
	return false
	

		
func dodge_effect():
	await get_tree().process_frame
	PopUpManager.pop_text("DODGED",global_position)
	HitstopManager.set_histop(0.35)
	SoundQueue.play("res://Sounds/teleport.wav")
	visible=false
	await HitstopManager.resume
	visible=true

func _enter_tree():
	EventManager.critted.connect(critted)
	tree_exiting.connect(EventManager.something_died)
	EventManager.round_start.connect(start_match)
	for group in groups:
		add_to_group(group)
	
	add_to_group("Ball")
	
	HitstopManager.set_stop.connect(hitstop_effect)
	bounce.connect(speed_bounce_boost)
	defeated.connect(destruction)
	stat_controller.stat_changed.connect(update_stats)
	stat_controller.set_base_stat("Ball.ball_scale",ball_scale)
	stat_controller.set_base_stat("Ball.velocity",velocity)
	stat_controller.set_base_stat("Ball.bounce_speed_boost",bounce_speed_boost)
	stat_controller.set_base_stat("Ball.normalizer_rate",normalizer_rate)
	stat_controller.set_base_stat("Ball.gravity_scale",gravity_scale)
	stat_controller.set_base_stat("Ball.dodge_rate",dodge_rate)
	stat_controller.set_base_stat("Ball.wall_collide",wall_collide)
	stat_controller.set_base_stat("Global.Enabled",enabled)

func destruction():
	queue_free()


var behaviour_script:BehaviourScript


func _ready():
	
	max_contacts_reported=10
	stat_controller.set_base_stat("Ball.collision_disabled",collision.disabled)
	stat_controller.set_base_stat("Ball.mass",mass)
	stat_controller.set_base_stat("Ball.freeze",freeze or freeze_physics)
	
	hitstop_effect(HitstopManager.hitstopped)
	readied.emit()
	for i in get_children():
		if i is BehaviourScript:
			behaviour_script=i
			
	
signal readied

func update_stats(stat_name,new_val):
	match stat_name:
		"Global.Enabled":
			stat_controller.set_base_stat("Ball.freeze",!new_val)
			if new_val:
				set_deferred("process_mode",Node.PROCESS_MODE_INHERIT)
			else:
				set_deferred("process_mode",Node.PROCESS_MODE_DISABLED)
		"Ball.ball_scale":
			ball_scale=new_val
			update_scale.emit()
			for child in get_children():
				if child is CollisionShape2D:
					child.scale=ball_scale*Vector2(1,1)
		"Ball.wall_collide":
			wall_collide=new_val
			update_collisions()
			
		"Ball.velocity":
			velocity=new_val
		"Ball.dodge_rate":
			dodge_rate=new_val
			set_dodge_rate.emit(new_val)
		"Ball.freeze":
			await get_tree().physics_frame
			
			if freeze_physics==false:
				freeze=new_val
			else:
				freeze=true
		"Ball.bounce_speed_boost":
			bounce_speed_boost=new_val
		"Ball.normalizer_rate":
			normalizer_rate=new_val
		"Ball.collision_disabled":
			collision.set_deferred("disabled",new_val)
		
		"Ball.gravity_scale":
			gravity_scale=new_val
			update_collisions()
		"Ball.linear_velocity":
			
			if freezed:
				#last_movement_vector=new_val
				prefreeze_l_velocity=new_val
			else:
				linear_velocity=new_val
				prefreeze_l_velocity=linear_velocity
		"Ball.mass":
			mass=new_val

func update_collisions():
	if gravity_scale==0.0:
		set_collision_mask_value(1,wall_collide)
		set_collision_mask_value(17,wall_collide)
	else:
		set_collision_mask_value(1,wall_collide)
		set_collision_mask_value(17,!grav_ignore_ceiling)

func set_team(t_id):
	team=t_id
	team_setted.emit(t_id)
	
func speed_bounce_boost():
	if gravity_scale==0.0:
		##IF boost is zero, bounce based off velocity
		if bounce_speed_boost==0.0:
			set_velocity(get_velocity().normalized() * (get_velocity().length()))
		else:
			set_velocity(get_velocity().normalized() * (velocity+bounce_speed_boost))


func get_velocity():
	if freezed:
		return prefreeze_l_velocity
	else:
		return linear_velocity

func set_velocity(val):
	stat_controller.set_base_stat("Ball.linear_velocity",val)

func add_velocity(val):
	stat_controller.set_base_stat("Ball.linear_velocity",get_velocity()+val)

func _physics_process(delta):
	#if name=="HiroBall":
	
		##print(linear_velocity.length())
	var target_vel = linear_velocity.normalized() * velocity
	var diff = target_vel - linear_velocity
	var strength = (diff.length()/15.0) * normalizer_rate

func _integrate_forces(state: PhysicsDirectBodyState2D):

	if linear_velocity==Vector2.ZERO:
		return
		
	var vel = state.linear_velocity

	
	if state.total_gravity != Vector2.ZERO:
		vel += state.total_gravity * state.step
	if gravity_scale==0.0:
		var current_speed = vel.length()

		if current_speed > 0.0:
			var new_speed = move_toward(
				current_speed,
				velocity,
				normalizer_rate*20 * state.step
			)

			vel = vel.normalized() * new_speed

	state.linear_velocity = vel
	prefreeze_l_velocity=state.linear_velocity 

func hitstop_effect(truefalse):
	if truefalse and freezed==false:
		hitstop.emit(true)
		freezed=true
		set_velocity(prefreeze_l_velocity)
		linear_velocity = Vector2.ZERO
		prefreeze_a_velocity=angular_velocity
		angular_velocity=0.0
		#gravity_scale = 0.0
	elif !truefalse and freezed==true:
		hitstop.emit(false)
		freezed=false
		set_velocity(prefreeze_l_velocity)
		angular_velocity=prefreeze_a_velocity
		#gravity_scale = prefreeze_gravity


func start_match():
	hitstop_effect(false)
	starter.emit()
	set_velocity((Vector2(randf()-0.5,randf()-0.5).normalized()*velocity))


func _on_body_entered(body):
	if freezed or HitstopManager.hitstopped:
		return
	if body is StaticBody2D:
		bounce.emit()
		bounce_wall.emit(body)
		bounce_sound()
		
	if body is BallBodyBase:
		bounce_ball.emit(body)
		if !body.bouncable || !bouncable:
			return
		bounce.emit()
		bounce_sound()

func bounce_sound():
	
	if bounce_sfx!="":
		SoundQueue.play(bounce_sfx,1.0,0.35)
		
func _on_area_2d_area_entered(area):
	pass
