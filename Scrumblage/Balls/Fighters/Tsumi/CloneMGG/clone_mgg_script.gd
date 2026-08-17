extends "res://Balls/Fighters/MGG/Mgg_script.gd"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	bullet_res = load("res://Balls/Fighters/Tsumi/CloneMGG/MggBullet.tscn")
