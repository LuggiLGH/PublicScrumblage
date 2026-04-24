extends BehaviourScript
var hyla:BallBodyBase
var res = preload("uid://dgguufp1xgmr1")
var sprite_list = [
	load("res://Balls/Fighters/Hyla/frog1.png"),
	load("res://Balls/Fighters/Hyla/frog2.png"),
	load("res://Balls/Fighters/Hyla/frog3.png")
]
func _ready():
	var resource = sprite_list.pick_random()
	$"../Visuals/Default".texture=resource
	
	$"../Visuals/Hurt".texture=resource
	super()
	ball.tree_exiting.connect(drop_powerup)
	await delay(0.5)
	sc.set_base_stat("HitProcessor.immune",false)
	

func drop_powerup():
	if !is_instance_valid(hyla):
		return
	var pu=res.instantiate()
	pu.team = ball.team
	pu.hyla = hyla
	print("HYLA")
	print(hyla)
	pu.global_position=ball.global_position
	
	ball.get_parent().call_deferred("add_child",pu)
