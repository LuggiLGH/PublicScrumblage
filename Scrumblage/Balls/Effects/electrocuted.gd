extends Node
var delay=1.0
var baller=null
var pot_bol=null
var pot_str
@onready var gpu_particles_2d:GPUParticles2D = $GPUParticles2D

func _init():
	EventManager._successfully_damaged_.connect(stuncheck)

func stuncheck(data):
	if data.get("ATTACKER")==self:
		baller=pot_bol
		gpu_particles_2d.amount+=pot_str
		gpu_particles_2d.global_position=baller.global_position
		gpu_particles_2d.lifetime+=0.05*pot_str

		if gpu_particles_2d.emitting!=true:
			gpu_particles_2d.emitting=true
		
		baller.set_velocity(baller.get_velocity().normalized())
		baller.stat_controller.add_modifier("Ball.velocity",1,0.01,"STUNSTOP")
		baller.stat_controller.add_modifier("Rotater.angular_velocity",1,0.01,"STUNSTOP")

func electrocute(ball:BallBodyBase,strength:int):
	await get_tree().create_timer(1.65).timeout
	if !is_instance_valid(ball):
		return
	pot_bol=ball
	pot_str=strength
	EventManager.hit.emit({"ATTACKER":self,"VICTIM":ball,"TYPE":"STATUS_EFFECT","DAMAGE":strength,"SFX":"res://Sounds/civilian-stun-gun-taser-zap_F_major.wav"})

	
	
	await get_tree().create_timer(0.2+0.05*strength).timeout
	if !is_instance_valid(ball):
		return
	ball.stat_controller.remove_modifier("STUNSTOP")
	queue_free()
	
func _process(delta):
	if baller!=null:
		gpu_particles_2d.global_position=baller.global_position
