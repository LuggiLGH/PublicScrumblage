extends Control
@export var star_point:Control


	
func visual_effect(grid_value):
	star_point.disable_rand_move=false
	#var tween = create_tween()
	#tween.set_ease(Tween.EASE_IN)
	#tween.set_trans(Tween.TRANS_SINE)
	#tween.tween_property(star_point, "move_interval", 0.5, 0.25)
	await get_tree().create_timer(0.25).timeout
	star_point.disable_rand_move=true
	star_point.move_marker(grid_value)
