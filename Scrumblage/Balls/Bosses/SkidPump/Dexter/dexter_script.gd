extends BehaviourScript


func _ready():
	super()
	%HealthManager.zero_health.connect(knockdown)
		
var revive_time=10
var _rt=0
var knocked_down=false

func knockdown():
	%DexterDown.visible=true
	knocked_down=true
	_rt=0
	ball.add_to_group("Invisible")
	sc.set_base_stat("HitProcessor.immune",true)
	sc.set_base_stat("Ball.velocity",0)
	sc.set_base_stat("Ball.bounce_speed_boost",0)
	sc.set_base_stat("Ball.ball_collide",false)
	sc.set_base_stat("Ball.collision_disabled",true)
	sc.set_base_stat("Hitbox.active",false)
	sc.set_base_stat("Rotater.rotation_rate",0)
	ball.set_velocity(ball.get_velocity().normalized())

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	%ReviveProgress.value = 100* (1.0-_rt/revive_time)
	if knocked_down:
		_rt+=delta
		if _rt>=revive_time:
			revive()

func revive ():
	knocked_down=false
	%HealthManager.update_health(30)
	ball.remove_from_group("Invisible")
	%DexterDown.visible=false
	sc.set_base_stat("Ball.velocity",850)
	sc.set_base_stat("HitProcessor.immune",false)
	sc.set_base_stat("Ball.ball_collide",true)
	sc.set_base_stat("Ball.bounce_speed_boost",450)
	sc.set_base_stat("Ball.collision_disabled",false)
	sc.set_base_stat("Hitbox.active",true)
	sc.set_base_stat("Rotater.rotation_rate",18)
	
	
	
