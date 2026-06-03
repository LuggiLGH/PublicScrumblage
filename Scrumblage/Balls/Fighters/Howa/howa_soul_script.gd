extends BehaviourScript
var hones:BallBodyBase
var value:float
func _ready():
	super()
	
func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	if !is_instance_valid(hones):
		return
	var dir = ball.global_position.direction_to(hones.global_position)
	ball.add_velocity(dir*16)
	
	var stuff = $"../Visuals/Area2D".get_overlapping_bodies()
	for i in stuff:
		if i == hones:
			hones.behaviour_script.gain_soul(value)
			ball.queue_free()
		
