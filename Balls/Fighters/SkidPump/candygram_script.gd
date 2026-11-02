extends Area2D
@onready var texture_progress_bar = $TextureProgressBar
var value:float=0.0
var gain :float= 5.5
signal collected
var full=false

func _ready():
	set_value(0.0)
	
func set_value(val:float):
	value=val
	texture_progress_bar.value=val
	
	if value>=100:
		full=true

func _on_body_entered(body):
	if full:
		return
	if body is BallBodyBase:
		if body.is_in_group("SPCandy"):
			set_value(value+gain)
			collected.emit(value)
			body.queue_free()
