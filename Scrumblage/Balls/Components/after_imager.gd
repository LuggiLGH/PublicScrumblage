## Use to create after image visual effect

extends Node
## Active enables the after images
@export var active:bool=true
@export var behav_script = get_parent()

## Visual node to duplicate for after images
@export var visual:VisualBody

## Delay is how long to wait before creating afterimage
@export var delay:float=0.1

## How much to shrink image to as it fades out
@export var shrink_scale:float = 0.5

## How long should afterimages last
@export var duration:float = 0.3

@export var starting_a:float = 0.9

var counter=0.0

func _process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	if !active:
		return
	counter+=delta
	
	if counter>delay:
		counter=0.0
		var visual_new=visual.duplicate(0)
		if visual_new.get_node_or_null("HealthLabel")!=null:
			visual_new.get_node("HealthLabel").queue_free()
		
		var v_scale = visual_new.scale
		behav_script.ball.get_parent().add_child(visual_new)
		visual_new.z_index=-1
		visual_new.position=behav_script.ball.global_position
		visual_new.get_node("AnimationPlayer").queue_free()
		var tween=get_tree().create_tween()
		tween.set_trans(Tween.TRANS_QUAD)
		tween.set_ease(Tween.EASE_OUT)
		visual_new.modulate.a=starting_a
		tween.tween_property(visual_new, "modulate:a", 0.0, duration)
		tween.parallel().tween_property(visual_new, "scale", v_scale*shrink_scale, duration)
	
		tween.finished.connect(visual_new.queue_free)
