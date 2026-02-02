extends Node
var delay=1.0
var baller=null
@onready var gpu_particles_2d:GPUParticles2D = $GPUParticles2D

func electrocute(ball:BallBodyBase,strength:int):
	await get_tree().create_timer(1.65).timeout
	baller=ball
	gpu_particles_2d.amount+=strength
	EventManager.hit.emit({"VICTIM":ball,"DAMAGE":strength,"SFX":"res://Sounds/lighter.wav"})
	ball.set_velocity(ball.get_velocity().normalized())
	gpu_particles_2d.global_position=baller.global_position
	gpu_particles_2d.lifetime+=0.03*strength

	if gpu_particles_2d.emitting!=true:
		gpu_particles_2d.emitting=true
	
	await get_tree().create_timer(0.35+0.125*strength).timeout
	queue_free()
	
func _process(delta):
	if baller!=null:
		baller.set_velocity(baller.get_velocity().normalized())
		gpu_particles_2d.global_position=baller.global_position
