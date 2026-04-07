extends Node
@onready var hc_8_script = $".."
@export var type:String="STUN"
func _ready():
	hc_8_script.tick_hit.connect(tick_process)

func tick_process(value,body):
	print(value)
	match type:
		"STUN":
			if value%2==0:
				StatusEffectManager.set_effect(body,"ELECTRO",1)
		
		"BURN":
			
			StatusEffectManager.set_effect(body,"BURNING",1,{"SOURCE":hc_8_script.ball})
		
		"FREEZE":
			StatusEffectManager.set_effect(body,"FREEZE",1)
		
		
		"HEAL":
			StatusEffectManager.set_effect(hc_8_script.base_ball,"HEALING",1)
