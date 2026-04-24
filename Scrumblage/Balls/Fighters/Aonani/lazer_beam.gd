extends Line2D
@export var ball:BallBodyBase
@export var id:String
@export var damage:float=1
@export var knockback:float=1
@export var laser_active: bool = false

var current_start: Vector2
var current_dir: Vector2
var current_distance: float

func lazer_process():
	if !laser_active:
		return
	
	var space = ball.get_world_2d().direct_space_state
	var shape = CircleShape2D.new()
	shape.radius = 12.0
	
	var query = PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0, current_start)
	query.motion = current_dir * current_distance
	query.exclude = [ball]
	##Collide layers for entities
	query.collision_mask = 1 << 6 
	
	var results = space.intersect_shape(query)
	
	for result in results:
		var body = result.collider
		lazer_hit(body)


func lazer_hit(body):
	if body is BallBodyBase and body != ball:
		if body.team == ball.team:
			return
		
		var dir = current_dir
		
		var data_dict = {
			"DAMAGE": damage,
			"VICTIM": body,
			"KNOCKBACK": knockback,
			"DIRECTION": dir,
			"HITSTOP_OVERRIDE": 0.01,
			"TYPE": "LAZER",
			"ID": id
		}
		
		EventManager.hit.emit(data_dict)
