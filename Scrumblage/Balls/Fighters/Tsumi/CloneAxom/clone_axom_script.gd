extends "res://Balls/Fighters/Axom/axom_script.gd"

func _ready():
	super()


func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var type = data["TYPE"]

	if attacker==ball:
		if type.has( "CONTACT"):
			$"../Visuals/Default".set_visual("Bite")
			bite_time=0.3
			SoundQueue.play("res://Sounds/teeth-chomp-fx.wav",1,0.3)
			Global.quake_trigger.emit(0.2)
			bite_strength+=1.5*victim.get_value_scale()
			update_bs()
