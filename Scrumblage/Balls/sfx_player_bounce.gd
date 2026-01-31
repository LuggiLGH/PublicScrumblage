extends AudioStreamPlayer2D
@export var ball:BallBodyBase

func _ready():
	ball.bounce.connect(play_bounce)

func play_bounce():
	play()
