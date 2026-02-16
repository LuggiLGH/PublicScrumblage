extends BehaviourScript
@onready var icon = $"../Icon"

func _ready():
	super()
	EventManager._successfully_damaged_.connect(hit_check)


func phil_is_thinking(res):
	if !is_instance_valid(icon):
		return
	icon.visible=true
	icon.texture=res
	
func phil_is_done():
	if !is_instance_valid(icon):
		return
	icon.visible=false

func hit_check(data):
	if !is_instance_valid(icon):
		return
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var critcheck = data["CRIT"]
	if attacker==ball:
		StatusEffectManager.set_effect(victim,"ELECTRO",1)
