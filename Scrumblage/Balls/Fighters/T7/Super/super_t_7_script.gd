extends "res://Balls/Fighters/T7/t_7_script.gd"
var pull_speed=40
func _ready():
	super()
	crush_value=30
	gain_punch=20
	thrust_speed=30
func _physics_process(delta):
	super(delta)
	
	if HitstopManager.hitstopped:
		return
	
	%Sucker.emitting=thrustering
	%BlackHoleShader.visible=thrustering
	if !thrustering:
		return
	for i in get_tree().get_nodes_in_group("Ball"):
		if i is BallBodyBase:
			if i.team==ball.team:
				continue
			var dir = i.global_position.direction_to(ball.global_position)
			i.add_velocity(dir*pull_speed)

func slow_down(dmg):
	if thrustering:
		meter_manager.lose_meter(dmg*15)
	else:
		meter_manager.lose_meter(dmg*5)
	
	
func jump():
	if thrustering==true:
		return
	thrustering=true
	health_manager.add_armor(1)
	power_sound()
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
