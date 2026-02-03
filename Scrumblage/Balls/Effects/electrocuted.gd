extends Node
var delay=1.0
var baller=null
@onready var gpu_particles_2d:GPUParticles2D = $GPUParticles2D

func electrocute(ball:BallBodyBase,strength:int):
	await get_tree().create_timer(1.65).timeout
	baller=ball
	gpu_particles_2d.amount+=strength
	EventManager.hit.emit({"VICTIM":ball,"TYPE":"STATUS_EFFECT","DAMAGE":strength,"SFX":"res://Sounds/civilian-stun-gun-taser-zap_F_major.wav"})

	gpu_particles_2d.global_position=baller.global_position
	gpu_particles_2d.lifetime+=0.1*strength

	if gpu_particles_2d.emitting!=true:
		gpu_particles_2d.emitting=true
	
	baller.set_velocity(baller.get_velocity().normalized())
	ball.stat_controller.add_modifier("Ball.velocity",1,0.01,"STUNSTOP")
	ball.stat_controller.add_modifier("Rotater.angular_velocity",1,0.01,"STUNSTOP")
	
	await get_tree().create_timer(0.25+0.1*strength).timeout
	ball.stat_controller.remove_modifier("STUNSTOP")
	queue_free()
	
func _process(delta):
	if baller!=null:
		baller.set_velocity(baller.get_velocity().normalized())
		gpu_particles_2d.global_position=baller.global_position
