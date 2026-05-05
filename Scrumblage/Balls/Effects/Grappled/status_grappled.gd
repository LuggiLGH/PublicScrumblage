extends StatusEffect
var delay=1.0

func check_apply(ball)->bool:
	if !super(ball):
		return false
	if ball.is_in_group("AntiGrapple"):
		return false
	return true

func set_target(ball,value,data):
	super(ball,value,data)
	set_counter(value)
	baller=ball
	var grappler = data["GRAPPLER"]
	grappler.tree_exiting.connect(clear_grapple)

func clear_grapple():
	ungrapple()

func hit_process(data):
	var victim = data["VICTIM"]
	if victim==baller:
		set_counter(counter-1)

func ungrapple():
	if is_instance_valid(baller):
		baller.stat_controller.remove_modifier("GRAPPLED")
	queue_free()
