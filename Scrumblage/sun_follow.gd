extends Sprite2D
var balls = []
var update_delay = 0.2
var timer:float = 0.0
var highest
func _ready() -> void:
	EventManager.round_start.connect(set_balls)

func set_balls():
	balls = get_tree().get_nodes_in_group("Main")
	for i in balls:
		i.tree_exiting.connect(eject.bind(i))
	highest = balls.front()

func eject(i):
	balls.erase(i)
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !highest:
		return
	timer +=delta
	if timer>update_delay:
		timer = 0.0
		highest = balls.front()
		for i in balls:
			if i.global_position.y < highest.global_position.y:
				highest = i 

	global_position.x = highest.global_position.x
