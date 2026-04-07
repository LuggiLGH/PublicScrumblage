extends AnimationTree
@onready var jm_ball = $"../.."


func _process(delta):
	var val = jm_ball.linear_velocity.normalized()*Vector2(1,-1)
	if val.length()==0.0:
		return
	set("parameters/blend_position",val)
