extends Node2D
@onready var left_win = $LeftWin
@onready var right_win = $RightWin

func _ready():
	add_to_group("WinQuote")
