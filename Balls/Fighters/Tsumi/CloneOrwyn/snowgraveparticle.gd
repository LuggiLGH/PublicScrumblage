extends GPUParticles2D

var sin_prog=0
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	sin_prog=sin_prog+delta*10
	
	process_material.emission_box_extents.x = 300+100*sin(sin_prog)
