extends BehaviourScript

var halted=false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	await delay(0.1)
	ball.bounce_wall.connect(halt.unbind(1))


func halt():
	if halted==true:
		return
	sc.set_base_stat("Ball.freeze_physics",true)
	sc.set_base_stat("Ball.velocity",0)
	ball.set_velocity(ball.get_velocity().normalized())
	sc.set_base_stat("Hitbox.active",false)
	$"../Visuals/BallMovementSync".enabled=false
	halted=true
var returning=false
func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
		
	if halted:
		for i in %PickupArea.get_overlapping_bodies():
			if i == ball.creator_ball:
				returning=true
		if returning:
			ball.global_position=lerp(ball.global_position,ball.creator_ball.global_position,10*delta)
			sc.set_base_stat("Ball.ball_scale",lerpf(sc.get_stat("Ball.ball_scale"),0.1,5*delta))
			if sc.get_stat("Ball.ball_scale") <=0.11:
				ball.queue_free()
				creator_script.collect_trident()
				return
	
