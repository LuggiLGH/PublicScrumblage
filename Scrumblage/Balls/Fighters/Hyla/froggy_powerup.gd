extends Node2D
@onready var area_2d = $Area2D
var team=-1
var data = {"ID":"HYLAPOWER"}
var active=false

func _ready():
	await get_tree().physics_frame
	active=true

func _on_area_2d_body_entered(body):
	if active==false:
		return
	if body is BallBodyBase:
		if body.team==team:
			if !body.is_in_group("Main"):
				return
			body.data_transfer.emit(data)
			body.set_velocity(body.get_velocity().normalized()*(body.get_velocity().length()+275))
			StatusEffectManager.set_effect(body,"HEALING",3)
			queue_free()
