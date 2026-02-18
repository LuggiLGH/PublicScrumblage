extends Node2D

@export var disable:bool=false
@export var rotater:Node2D


func _ready():
	rotater.angulize.connect(flip)
	
	
func flip(dir):
	if disable==true:
		return
	if scale.y==dir or dir==0.0:
		return
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(self, "scale:y", 0.0, 0.175)
	
	tween.tween_property(self, "scale:y",dir, 0.175)
