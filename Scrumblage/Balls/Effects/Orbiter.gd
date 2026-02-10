extends Node2D

@export var orbit_radius: float = 80
@export var rotation_speed: float = 1.5

var things: Array[Node2D] = []
var angle_offset: float = 0.0

func add_orbit_sprite(thing):
	add_child(thing)

	things.append(thing)

	update_spacing()

func update_spacing():
	var count = things.size()
	if count == 0:
		return

	for i in range(count):
		var angle = (TAU * i) / count

		things[i].position = Vector2(
			cos(angle),
			sin(angle)
		) * orbit_radius

func _process(delta):
	rotation += rotation_speed * delta
