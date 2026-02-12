extends BehaviourScript

var res = preload("uid://dgguufp1xgmr1")
func _ready():
	super()
	ball.tree_exiting.connect(drop_powerup)
	

func drop_powerup():
	var pu=res.instantiate()
	pu.team = ball.team
	pu.global_position=ball.global_position
	
	ball.get_parent().call_deferred("add_child",pu)
