extends Line2D
@onready var marker: Marker2D = $"../../Marker"
var queue : Array

var TRUE_LENGTH : int

@export var MAX_LENGTH : int

func _ready() -> void:
	var fps_mult = Engine.get_frames_per_second() / 60
	TRUE_LENGTH = MAX_LENGTH * fps_mult

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var fps_mult = Engine.get_frames_per_second() / 60
	TRUE_LENGTH = MAX_LENGTH * fps_mult
	if HitstopManager.hitstopped: return
	var pos = marker.global_position
	queue.push_front(pos)
	if queue.size() > TRUE_LENGTH:
		queue.pop_back()
	clear_points()
	for point in queue:
		add_point(point)
