extends Line2D

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped: return
	add_point(get_parent().global_position)
	if points.size() > 20:
		remove_point(0)
	pass
