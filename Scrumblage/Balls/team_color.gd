extends Sprite2D
@export var ball:BallBodyBase


func _ready():
	ball.team_setted.connect(set_team)
	if !Global.team_fight:
		visible=false or true
	
func set_team(t_id:int):
	match t_id:
		1:
			modulate=Color(0.794, 0.0, 0.167, 1.0)
		2:
			modulate=Color(0.0, 0.336, 0.893, 1.0)
