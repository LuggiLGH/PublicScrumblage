extends Node

@export var anti_rotate_target : Node

func _process(delta):
	anti_rotate_target.rotation = -anti_rotate_target.get_parent().rotation
