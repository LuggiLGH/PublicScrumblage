extends Node2D


@export var hit_flipper:Node


func _ready():
	hit_flipper.angulize.connect(flip)
	
	
func flip(dir):
	if scale.y==dir or dir==0.0:
		return
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN_OUT)

	# Shrink horizontally (looks like turning sideways)
	tween.tween_property(self, "scale:y", 0.0, 0.175)


	# Expand back out
	tween.tween_property(self, "scale:y",dir, 0.175)
