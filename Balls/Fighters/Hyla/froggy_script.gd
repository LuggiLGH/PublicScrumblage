extends BehaviourScript
var hyla:BallBodyBase
var res = preload("uid://dgguufp1xgmr1")
var sprite_list = [
	load("res://Balls/Fighters/Hyla/frog1.png"),
	load("res://Balls/Fighters/Hyla/frog2.png"),
	load("res://Balls/Fighters/Hyla/frog3.png")
]

var summer_sprite_list = [
	load("res://Balls/Fighters/Hyla/summerfrog1.png"),
	load("res://Balls/Fighters/Hyla/summerfrog2.png"),
	load("res://Balls/Fighters/Hyla/summerfrog3.png")
]

var halloween_sprite_list = [
	preload("res://Balls/Fighters/Hyla/hylaHW_frog1.png"),
	preload("res://Balls/Fighters/Hyla/hylaHW_frog2.png"),
	preload("res://Balls/Fighters/Hyla/hylaHW_frog3.png"),
]
func _ready():
	super()
	ball.tree_exiting.connect(drop_powerup)
	var resource = sprite_list.pick_random()
	if ball.skin=="Summer":
		resource = summer_sprite_list.pick_random()
	if ball.skin == "Halloween":
		resource = halloween_sprite_list.pick_random()
		
	$"../Visuals/Default/Default".texture=resource
	$"../Visuals/Hurt/Hurt".texture=resource
	await delay(0.5)
	sc.set_base_stat("HitProcessor.immune",false)
	

func drop_powerup():
	if !is_instance_valid(hyla):
		return
	var pu=res.instantiate()
	pu.team = ball.team
	pu.hyla = hyla
	pu.global_position=ball.global_position
	
	ball.get_parent().call_deferred("add_child",pu)
