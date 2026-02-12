extends StatusEffect
var delay=1.0
var baller:BallBodyBase=null
@export var gpu_particles_2d:GPUParticles2D


func set_target(ball,value):
	super(ball,value)
	counter=value
	sleep(ball)
	baller.stat_controller.add_modifier("Ball.velocity",1,0.2,"SLEEPING")
	baller.stat_controller.add_modifier("Hitbox.collision_disabled",1,true,"SLEEPING")
	
	if gpu_particles_2d.emitting!=true:
		gpu_particles_2d.emitting=true
	tree_exiting.connect(wakeup)
	
func wakeup():
	baller.stat_controller.remove_modifier("SLEEPING")

func update(value):
	counter +=value
	

func sleep(ball):
	baller=ball
	if counter<=0:
		queue_free()
	
	await STimer.delay(1.0)
	if !is_instance_valid(ball):
		queue_free()
	
	counter-=1
	sleep(ball)
	
func _physics_process(delta):
	if baller!=null and is_instance_valid(baller):
		
		gpu_particles_2d.amount_ratio=(counter/5.0)
		gpu_particles_2d.global_position=baller.global_position
