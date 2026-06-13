extends "res://Balls/Fighters/Axom/axom_script.gd"
@onready var health_drainer: Node = $"../HealthManager/HealthDrainer"

func _ready():
	bite_strength=6
	super()
	meter_gain_rate=15
	meter_lose_rate=40
	hitstop_emerge=0.0
	dive_pitch=1.35
	dive_volume=0.6

func interval_calc():
	return lerp(0.1, 0.5,  pow(clamp(meter_manager.meter / 100.0, 0.0, 1.0),1.25))
	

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
		


func update_bs():
	sc.set_base_stat("SplashDamager.damage",floor(bite_strength))

func swim(truefalse:bool):
	super(truefalse)
	health_drainer.active=!swimming
