extends CanvasItem

@export var skin_name:="Summer"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	EventManager.round_set.connect(set_visual)

func set_visual():
	visible=skin_name==EventManager.skin_mode
