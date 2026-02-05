extends Node
var delay=1.0
var baller=null
@onready var gpu_particles_2d = $GPUParticles2D

func burn(ball,strength:int):
	baller=ball
	if strength<=0:
		queue_free()
	
	await get_tree().create_timer(0.75).timeout
	if !is_instance_valid(ball):
		return
	EventManager.hit.emit({"VICTIM":ball,"TYPE":"STATUS_EFFECT","DAMAGE":1,"HITSTOP_OVERRIDE":0.01,"SFX":"res://Sounds/lighter.wav"})
	if gpu_particles_2d.emitting!=true:
		gpu_particles_2d.emitting=true
	burn(ball,strength-1)
	
func _process(delta):
	if baller!=null:
		gpu_particles_2d.global_position=baller.global_position
