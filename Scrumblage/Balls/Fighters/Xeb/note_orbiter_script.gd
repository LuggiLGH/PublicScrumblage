extends BehaviourScript


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	%ClashBouncer.clash.connect(destroy)

func destroy():
	ball.queue_free()
