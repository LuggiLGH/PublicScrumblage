extends StatusEffect
var delay=1.0
var baller:BallBodyBase=null
@export var gpu_particles_2d:GPUParticles2D


func set_target(ball,value):
	super(ball,value)
	counter=value
	burn(ball)
	if gpu_particles_2d.emitting!=true:
		gpu_particles_2d.emitting=true

func update(value):
	counter +=value
	return self
	

func check_apply(ball)->bool:
	
	if !super(ball):
		return false
	if ball.is_in_group("AntiBurn"):
		return false
	return true
	
func burn(ball):
	baller=ball
	if counter<=0:
		queue_free()
	
	await STimer.delay(0.5)
	if !is_instance_valid(ball):
		return
	EventManager.hit.emit({"VICTIM":ball,"TYPE":"STATUS_EFFECT","DAMAGE":1,"HITSTOP_OVERRIDE":0.01,"SFX":"res://Sounds/lighter.wav",
	"ID":"STATUS_BURNING"})
	counter-=1
	burn(ball)
	
func _physics_process(delta):
	if baller!=null and is_instance_valid(baller):
		gpu_particles_2d.global_position=baller.global_position
