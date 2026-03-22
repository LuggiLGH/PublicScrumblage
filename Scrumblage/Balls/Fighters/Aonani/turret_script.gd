extends BehaviourScript

@onready var rotater = $"../Rotater"
@onready var line = $"../Line2D"

@export var max_length: float = 1500.0

var battery = 0.0
var max_battery = 2.2
var laser_active = false

var base_script


func _ready():
	super()
	$LazerLooper.trigger.connect(lazer_process)
	line.visible = false
	

func lazer_fill():
	battery = max_battery
	set_lazer(true)


func set_lazer(truefalse):
	laser_active = truefalse
	line.visible = truefalse


func _process(delta):
	if HitstopManager.hitstopped:
		return
	
	if laser_active:
		lazer()
		
	if battery > 0.0:
		battery -= delta
		if battery <= 0.0:
			set_lazer(false)


var current_start : Vector2
var current_dir : Vector2
var current_distance : float


func lazer():
	var start = ball.global_position
	var dir = Vector2.RIGHT.rotated(rotater.rotation).normalized()
	
	var space = ball.get_world_2d().direct_space_state
	
	# --- RAYCAST (walls only, layer 1) ---
	var ray_query = PhysicsRayQueryParameters2D.create(start, start + dir * max_length)
	ray_query.exclude = [ball]
	ray_query.collision_mask = 1
	
	var ray_result = space.intersect_ray(ray_query)
	
	var end_point = start + dir * max_length
	
	if ray_result:
		end_point = ray_result.position
	
	var distance = start.distance_to(end_point)
	
	# store for hit processing
	current_start = start
	current_dir = dir
	current_distance = distance
	
	# --- DRAW LASER ---
	line.clear_points()
	line.add_point(line.to_local(start))
	line.add_point(line.to_local(end_point))
	line.width=dynamic_width() 
	
func dynamic_width():
	return 55*pow(battery/max_battery,1.8) 

func lazer_process():
	if !laser_active:
		return
	
	var space = ball.get_world_2d().direct_space_state
	
	# --- SHAPE QUERY (piercing all enemies) ---
	var shape = CircleShape2D.new()
	shape.radius = dynamic_width()
	
	var query = PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0, current_start)
	query.motion = current_dir * current_distance
	query.exclude = [ball]
	query.collision_mask = 1 << 6  # layer 7 (enemies)
	
	var results = space.intersect_shape(query)
	
	for result in results:
		var body = result.collider
		lazer_hit(body)


func lazer_hit(body):
	if body is BallBodyBase and body != ball:
		
		# --- TEAM CHECK ---
		if body.team == ball.team:
			return
		
		var dir = current_dir

		var data_dict = {
			"DAMAGE": 1,
			"VICTIM": body,
			"KNOCKBACK": 0.35,
			"DIRECTION": dir,
			"HITSTOP_OVERRIDE": 0.01,
			"TYPE": "LAZER",
			"ID": "AONLAZER"
		}
		
		EventManager.hit.emit(data_dict)
