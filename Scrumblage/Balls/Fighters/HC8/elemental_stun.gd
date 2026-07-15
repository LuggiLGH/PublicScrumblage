extends Node
@onready var hc_8_script = $".."
@export var type:String="STUN"
func _ready():
	hc_8_script.tick_hit.connect(tick_process)

func tick_process(value,body):
	match type:
		"STUN":
			if value%4==0:
				StatusEffectManager.set_effect(hc_8_script.ball,body,"ELECTRO",2)
		
		"BURN":
			if value%2==0:
				StatusEffectManager.set_effect(hc_8_script.ball,body,"BURNING",1,{"SOURCE":hc_8_script.ball})
		
		"FREEZE":
			StatusEffectManager.set_effect(hc_8_script.ball,body,"CHILLED",0.75)
		
		
		"HEAL":
			if value%2==0:
				StatusEffectManager.set_effect(hc_8_script.ball,hc_8_script.base_ball,"HEALING",1)
