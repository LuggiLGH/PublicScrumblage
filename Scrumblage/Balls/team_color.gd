extends Sprite2D
@export var ball:BallBodyBase
@export var visuals:Node2D

func _enter_tree():
	if visuals!=null and ball==null:
		ball=visuals.ball
	
func _ready():
	ball.team_setted.connect(set_team)
	if !Global.team_fight and false:
		visible=false
	
func set_team(t_id:int):
	match t_id:
		1:
			modulate=Color(0.794, 0.0, 0.167, 1.0)
		2:
			modulate=Color(0.0, 0.336, 0.893, 1.0)
