extends "res://Balls/Fighters/Hyla/froggy_script.gd"


func _ready():
	res = load("res://Balls/Fighters/Tsumi/CloneHyla/cbr_p.tscn")
	sprite_list = [load("res://Balls/Fighters/Tsumi/CloneHyla/hpwup.png")]
	summer_sprite_list=[load("res://Balls/Fighters/Tsumi/CloneHyla/hpwup.png")]

	super()
