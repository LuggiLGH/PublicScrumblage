extends Node
@onready var froggy_ball = $".."

var res = preload("uid://dgguufp1xgmr1")
func _ready():
	froggy_ball.tree_exiting.connect(drop_powerup)
	

func drop_powerup():
	var pu=res.instantiate()
	pu.team = froggy_ball.team
	pu.global_position=froggy_ball.global_position
	
	froggy_ball.get_parent().call_deferred("add_child",pu)
