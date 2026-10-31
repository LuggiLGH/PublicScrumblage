extends BehaviourScript

@onready var suck = $"../Suck"
var prog=0.0
var lifetime = 10.0

func _ready():
	super()
	%AudioStreamPlayer.play()
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	lifetime-=delta
	prog+=delta*40
	for i in suck.get_overlapping_bodies():
		if i is BallBodyBase:
			if i.team==ball.team:
				continue
			var dir = i.global_position.direction_to(ball.global_position)
			i.add_velocity(dir*35)
			
	sc.set_base_stat("Ball.ball_scale",1-0.04*sin(prog))
	if lifetime<=0.0:
		ball.queue_free()
