extends Line2D
@export var target: Node2D
var queue : Array
@export var MAX_LENGTH : int

var TRUE_LENGTH : int

##If goes invisible, reset trail length
@export var invis_reset:bool=true

func _ready() -> void:
	var fps_mult = Engine.get_frames_per_second() / 60
	TRUE_LENGTH = MAX_LENGTH * fps_mult
	global_position=Vector2(0,0)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var fps_mult = Engine.get_frames_per_second() / 60
	TRUE_LENGTH = MAX_LENGTH * fps_mult
	if HitstopManager.hitstopped: return
	visible= target.is_visible_in_tree()
	if visible==false:
		queue.clear()
		clear_points()
	else:
		var pos = target.global_position
		queue.push_front(pos)
		if queue.size() > TRUE_LENGTH:
			queue.pop_back()
		clear_points()
		for point in queue:
			add_point(point)
