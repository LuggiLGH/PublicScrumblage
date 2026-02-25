extends Node

var team=-1
var data = {"ID":"HYLAPOWER"}
var active=false

func _ready():
	await get_tree().physics_frame
	active=true
