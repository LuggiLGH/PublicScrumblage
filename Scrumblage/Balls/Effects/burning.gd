extends StatusEffect
var delay=1.0
var baller:BallBodyBase=null
@export var gpu_particles_2d:GPUParticles2D

func set_target(ball,value):
	super(ball,value)
	burn(ball,value)

func burn(ball,strength:int):
	baller=ball
	if strength<=0:
		queue_free()
	
	await STimer.delay(0.75)
	if !is_instance_valid(ball):
		return
	EventManager.hit.emit({"VICTIM":ball,"TYPE":"STATUS_EFFECT","DAMAGE":1,"HITSTOP_OVERRIDE":0.01,"SFX":"res://Sounds/lighter.wav"})
	if gpu_particles_2d.emitting!=true:
		gpu_particles_2d.emitting=true
	burn(ball,strength-1)
	
func _physics_process(delta):
	if baller!=null and is_instance_valid(baller):
		gpu_particles_2d.global_position=baller.global_position
