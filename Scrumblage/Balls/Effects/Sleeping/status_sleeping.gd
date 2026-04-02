extends StatusEffect
var delay=1.0
var baller:BallBodyBase=null
@export var gpu_particles_2d:GPUParticles2D

func damage_check(data:Dictionary):
	var victim=data["VICTIM"]
	var dmg=data["DAMAGE"]
	var type=data["TYPE"]
	if type=="STATUS_EFFECT":
		return
	if victim==baller:
		counter=0.0
	return

func check_apply(ball)->bool:
	
	if !super(ball):
		return false
	if ball.is_in_group("AntiSleep"):
		return false
	return true

func set_target(ball,value):
	super(ball,value)
	EventManager._successfully_damaged_.connect(damage_check)
	counter=value
	baller=ball
	baller.stat_controller.add_modifier("ContactDamager.enabled",2,false,"SLEEPING")
	baller.stat_controller.add_modifier("Hitbox.collision_disabled",2,true,"SLEEPING")
	baller.stat_controller.add_modifier("BehaviourScript.behaviour_active",2,false,"SLEEPING")
	baller.stat_controller.add_modifier("Rotater.bounce_spin_boost",1,0.1,"SLEEPING")
	
	baller.stat_controller.add_modifier("Mood.disabled",2,true,"SLEEPING")
	
	baller.stat_controller.add_modifier("Rotater.aiming",2,false,"SLEEPING")
	baller.stat_controller.add_modifier("Rotater.rotation_rate",1,(0.1),"SLEEPING")
	baller.stat_controller.add_modifier("Ball.velocity",1,0.1,"SLEEPING")
	
	if gpu_particles_2d.emitting!=true:
		gpu_particles_2d.emitting=true
	
	EventManager._successfully_damaged_.connect(hit_process)
	

func hit_process(data):
	var victim = data["VICTIM"]
	if victim==baller:
		counter-=1
		
	
func wakeup():
	gpu_particles_2d.amount_ratio=0.0
	var done=true
	await STimer.delay(0.15)
	if is_instance_valid(baller):
		baller.stat_controller.remove_modifier("SLEEPING")
	queue_free()
	
var done=false
func update(value):
	counter +=value
	return self

func _physics_process(delta):
	if baller==null or !is_instance_valid(baller):
		return
	gpu_particles_2d.global_position=baller.global_position
	if done:
		return
	counter-=delta
	
	if counter<=0:
		wakeup()
		
