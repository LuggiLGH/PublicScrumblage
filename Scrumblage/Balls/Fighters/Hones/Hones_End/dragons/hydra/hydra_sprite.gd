extends "res://Balls/Fighters/Hones/Hones_End/animated_skin_swapper.gd"

@export var active : bool = true

func _process(delta):
	if active:
		looper += delta

	if looper >= 3.0 / 30.0:
		looper -= 3.0 / 30.0

		if frame >= hframes * vframes-1:
			frame = 0
		else:
			
			frame += 1
