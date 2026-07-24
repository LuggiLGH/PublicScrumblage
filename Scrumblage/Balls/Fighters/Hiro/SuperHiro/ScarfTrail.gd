extends Line2D

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	add_point(get_parent().global_position)
	if points.size() > 20:
		remove_point(0)
	pass
