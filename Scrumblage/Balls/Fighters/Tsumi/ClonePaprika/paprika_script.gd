extends "res://Balls/Fighters/Paprika/paprika_script.gd"
const CLONE_PAPRIKA_CLONE = preload("uid://cm6tk1bjdp2yj")

func _ready() -> void:
	super()
	clone_resource = CLONE_PAPRIKA_CLONE
