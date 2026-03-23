extends Node2D
@onready var left_win = $LeftWin
@onready var right_win = $RightWin

func _ready():
	add_to_group("WinQuote")
	modulate.a=0.0


func fade_in():
	modulate.a=0.0
	
	var tween=create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(self,"modulate:a",1.0,1.0)
