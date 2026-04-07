extends Node2D
@export var rotate_orbiters:bool=false
@export var orbit_radius: float = 80
@export var rotation_speed: float = 1.5

var things: Array[Node2D] = []
var angle_offset: float = 0.0

func add_orbit_thing(thing):
	add_child(thing)
	thing.tree_exiting.connect(remove_thing.bind(thing))

	things.append(thing)

	update_spacing()

func remove_thing(thing):
	things.erase(thing)
	
func update_spacing():
	var count = things.size()
	if count == 0:
		return

	for i in range(count):
		var angle = (TAU * i) / count
		things[i].position = Vector2(cos(angle),sin(angle)) * orbit_radius
	update_rotates()
		
func change_radius(val):
	orbit_radius=val
	update_spacing()
	
func update_rotates():
	if rotate_orbiters:
		for thing in things:
			thing.rotation = thing.position.angle() + PI/2

func _process(delta):
	
	update_rotates()
	if HitstopManager.hitstopped:
		return
	rotation += rotation_speed * delta
	
