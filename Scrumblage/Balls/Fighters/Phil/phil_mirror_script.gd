extends BehaviourScript
@onready var icon = $"../Icon"

func _ready():
	super()
	EventManager._successfully_damaged_.connect(hit_check)


func phil_is_thinking(res):
	icon.visible=true
	icon.texture=res
	
func phil_is_done():
	icon.visible=false

func hit_check(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var critcheck = data["CRIT"]
	if attacker==ball:
		StatusEffectManager.set_effect(victim,"ELECTRO",1)
