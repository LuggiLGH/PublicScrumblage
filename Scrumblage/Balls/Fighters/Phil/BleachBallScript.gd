extends BehaviourScript
var str
var bb=load("res://Balls/Fighters/Phil/BleachBath.tscn")
func _ready():
	super()
	
	tree_exiting.connect(spawn_field)
	await STimer.delay(1.0)
	ball.queue_free()
	
func spawn_field():
	var bath = bb.instantiate()
	bath.set_team(ball.team)
	bath.global_position=ball.global_position
	ball.get_parent().call_deferred("add_child",bath)
	bath.str=str
