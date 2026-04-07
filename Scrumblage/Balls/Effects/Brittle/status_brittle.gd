extends StatusEffect
var delay=1.8


func _ready():
	EventManager._successfully_damaged_.connect(hit_process)

func hit_process(data):
	var victim = data["VICTIM"]
	var type = data["TYPE"]
	if victim==baller:
		if type != "STATUS_EFFECT":
			print("hi")
			EventManager.hit.emit({"VICTIM":baller,"TYPE":"STATUS_EFFECT","DAMAGE":counter,"HITSTOP_OVERRIDE":min(0.3,0.1+counter*0.02),"SFX":"res://Sounds/lighter.wav",
			"ID":"STATUS_BURNING"})
			queue_free()

func set_target(ball,value,data):
	super(ball,value,data)
	
	
	set_counter(value)
	
	brittle_loop(ball)


func update(value,data):
	set_counter(counter+value)
	
	return self
	

func check_apply(ball)->bool:
	
	if !super(ball):
		return false
	if ball.is_in_group("AntiBrittle"):
		return false
	return true
	
func brittle_loop(ball):
	baller=ball
	if counter<=0:
		queue_free()
		return
	
	set_counter(counter)
	
	await STimer.delay(1)
	if !is_instance_valid(ball):
		return
	
	set_counter(counter-1)
	brittle_loop(ball)
	
@onready var overlay = $Overlay


	
