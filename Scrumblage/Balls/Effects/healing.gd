extends Node
var delay=1.0
var baller=null
@onready var gpu_particles_2d = $GPUParticles2D

func heal(ball,strength:int):
	baller=ball
	if strength<=0:
		queue_free()
	
	await get_tree().create_timer(0.5).timeout
	if !is_instance_valid(ball):
		return
	var sc :StatController=ball.stat_controller
	if gpu_particles_2d.emitting!=true:
		gpu_particles_2d.emitting=true
	sc.set_base_stat("HealthManager.health",sc.get_stat("HealthManager.health")+1)
	heal(ball,strength-1)
	
func _process(delta):
	if baller!=null:
		gpu_particles_2d.global_position=baller.global_position
