extends Node2D

var arena_size=1.0

var target_size=1.0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	arena_size=lerpf(arena_size,target_size,0.5*delta)
	scale=arena_size*Vector2(1,1)


func arena_update(val):
	target_size=val
	if val ==3:
		target_size=0.9
	elif val ==2:
		target_size=0.8
