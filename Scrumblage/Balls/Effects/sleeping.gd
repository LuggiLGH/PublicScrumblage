extends StatusEffect
var delay=1.0
var baller:BallBodyBase=null
@export var gpu_particles_2d:GPUParticles2D


func set_target(ball,value):
	super(ball,value)
	counter=value
	sleep(ball)
	baller.stat_controller.add_modifier("Hitbox.collision_disabled",2,true,"SLEEPING")
	baller.stat_controller.add_modifier("BehaviourScript.behaviour_active",2,false,"SLEEPING")
	baller.stat_controller.add_modifier("Rotater.bounce_spin_boost",1,0.01,"SLEEPINGSLOW")
	
	if gpu_particles_2d.emitting!=true:
		gpu_particles_2d.emitting=true
	tree_exiting.connect(wakeup)
	
	EventManager._successfully_damaged_.connect(hit_process)

func hit_process(data):
	var victim = data["VICTIM"]
	if victim==baller:
		counter-=1
		
	
func wakeup():
	if is_instance_valid(baller):
		baller.stat_controller.remove_modifier("SLEEPING")
		baller.stat_controller.remove_modifier("SLEEPINGSLOW")
	

func update(value):
	counter +=value
	

func sleep(ball):
	
	baller=ball
	baller.stat_controller.remove_modifier("SLEEPINGSLOW")
	baller.stat_controller.add_modifier("Rotater.rotation_rate",1,max(0.01,1.0-(0.8+counter*0.1)),"SLEEPINGSLOW")
	baller.stat_controller.add_modifier("Ball.velocity",1,max(0.01,1-(0.8+counter*0.1)),"SLEEPINGSLOW")
	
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
