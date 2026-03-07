extends Sprite2D
var tween:Tween
func _ready():
	EventManager.critted.connect(crit_appear.unbind(1))
	HitstopManager.set_stop.connect(stop_check)
	visible=false

func crit_appear():
	visible=true
	

func stop_check(truefalse):
	if visible and !truefalse:
		visible=false
