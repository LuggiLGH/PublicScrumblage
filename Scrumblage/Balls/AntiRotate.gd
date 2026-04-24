extends Node
@export var target:Node

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	target.global_rotation_degrees=0
