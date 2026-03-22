extends BehaviourScript

@onready var rotater = $"../Rotater"
@onready var line = $"../Line2D"
@onready var lazer_looper = $LazerLooper

@export var max_length: float = 1000.0

var laser_active: bool = false
var cd = 0.0

# --- STORED LASER DATA (IMPORTANT) ---
var current_start: Vector2
var current_dir: Vector2
var current_distance: float

func _ready():
	super()
	lazer_looper.trigger.connect(lazer_process)
	meter_manager.meter_full.connect(spawnthing)
	ball.tree_exiting.connect(delete_list)


func set_active(truefalse):
	laser_active = truefalse
	line.visible = truefalse
	
	if truefalse:
		sc.set_base_stat("Rotater.rotation_rate", 0.75)
		sc.set_base_stat("Rotater2.rotation_rate", 7.5)
		sc.set_base_stat("Ball.velocity", 100.0)
		sc.set_base_stat("Ball.bounce_speed_boost", 0.0)
	else:
		sc.set_base_stat("Rotater.rotation_rate", 3)
		sc.set_base_stat("Rotater2.rotation_rate", 4)
		sc.set_base_stat("Ball.velocity", 400.0)
		sc.set_base_stat("Ball.bounce_speed_boost", 240.0)


const piece_resource = preload("uid://605o8hh86qpb")
var piece_list = []

@onready var meter_manager = $"../MeterManager"


func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	
	if !laser_active:
		cd += delta
		if cd > 4.5:
			set_active(true)
	else:
		cd -= delta * 1.5
		if cd <= 0.0:
			set_active(false)
	
	meter_manager.gain_meter(6.5 * delta)
	
	if !laser_active:
		return
	
	update_laser()


# -------------------------
# LASER VISUAL + DATA
# -------------------------
func update_laser():
	line.clear_points()
	
	var start = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual".global_position
	var dir = Vector2.RIGHT.rotated(rotater.rotation).normalized()
	
	var space = ball.get_world_2d().direct_space_state
	
	# --- WALL RAYCAST ---
	var query = PhysicsRayQueryParameters2D.create(start, start + dir * max_length)
	query.exclude = [ball]
	query.collision_mask = 1
	
	var result = space.intersect_ray(query)
	
	var end_point = start + dir * max_length
	
	if result:
		end_point = result.position
	
	var distance = start.distance_to(end_point)
	
	# --- STORE FOR SHAPE SWEEP ---
	current_start = start
	current_dir = dir
	current_distance = distance
	
	# --- DRAW ---
	line.add_point(line.to_local(start))
	line.add_point(line.to_local(end_point))


# -------------------------
# PIERCING HIT DETECTION
# -------------------------
func lazer_process():
	if !laser_active:
		return
	
	var space = ball.get_world_2d().direct_space_state
	
	# --- SHAPE SWEEP ---
	var shape = CircleShape2D.new()
	shape.radius = 12.0  # thickness of laser (tweak this!)
	
	var query = PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0, current_start)
	query.motion = current_dir * current_distance
	query.exclude = [ball]
	query.collision_mask = 1 << 6  # enemies layer
	
	var results = space.intersect_shape(query)
	
	for result in results:
		var body = result.collider
		lazer_hit(body)


# -------------------------
# HIT LOGIC
# -------------------------
func lazer_hit(body):
	if body is BallBodyBase and body != ball:
		
		# --- CLONE INTERACTION ---
		if piece_list.has(body):
			body.get_node("TurretScript").lazer_fill()
		
		# --- TEAM CHECK ---
		if body.team == ball.team:
			return
		
		var dir = current_dir
		
		var data_dict = {
			"DAMAGE": 1,
			"VICTIM": body,
			"KNOCKBACK": 0.8,
			"DIRECTION": dir,
			"HITSTOP_OVERRIDE": 0.01,
			"TYPE": "LAZER",
			"ID": "AONLAZER"
		}
		
		EventManager.hit.emit(data_dict)


# -------------------------
# CLONE STUFF (UNCHANGED)
# -------------------------
func spawnthing():
	meter_manager.clear_meter()
	var clone: BallBodyBase = piece_resource.instantiate()
	clone.position = ball.position
	piece_list.append(clone)
	clone.prefreeze_l_velocity = ball.get_velocity().normalized()
	clone.tree_exiting.connect(remove_clone.bind(clone))
	
	clone.hitstop_effect(ball.freezed)
	ball.get_parent().call_deferred("add_child", clone)
	
	await clone.ready
	clone.get_node("TurretScript").base_script = self
	clone.set_team(ball.team)
	clone.set_velocity(Global.get_random_direction())


func delete_list():
	for i in piece_list:
		i.queue_free()


func remove_clone(thing):
	piece_list.erase(thing)
