extends "res://Balls/Fighters/Beta/beta_script.gd"



func _ready():
	super()
	meter_manager.meter=95
	lose_meter_rate=0.0
	gain_meter_rate=5
	base_damage = 2
	ability_damage = 2

func ability():
	super()
	sc.set_base_stat("HitboxDamager.crit_chance",0.0)
