extends BehaviourScript


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	await get_tree().process_frame
	var randval=randf()
	if randval>0.66:
		$"../Visuals/Default/Default".texture = load("res://Balls/Bosses/SkidPump/Aspen/Card_2.png")
	elif randval>0.33:
		$"../Visuals/Default/Default".texture = load("res://Balls/Bosses/SkidPump/Aspen/Card_3.png")
