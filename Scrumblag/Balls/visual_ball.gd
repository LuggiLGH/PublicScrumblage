extends Node2D
class_name VisualBody
@export var max_offset :float= 12.0   

var quake := 0.0
var original_position: Vector2

func _ready():
	original_position = position

func add_quake(amount: float):
	quake = max(quake, amount)

func _physics_process(delta):
	if quake <= 0.0:
		position = original_position
		return

	var offset = Vector2(randf_range(-1.0, 1.0),randf_range(-1.0, 1.0)) * max_offset*min(quake,1.5)

	position = original_position + offset

	quake = max(quake - delta*10, 0.0)
