extends "res://Balls/Fighters/Beta/beta_script.gd"



func _ready():
	super()
	beta_scale=1.1
	scl=0.25
	meter_manager.meter=95
	lose_meter_rate=20
	gain_meter_rate=20
	base_damage = 2
	ability_damage = 2

func ability():
	super()
	sc.set_base_stat("HitboxDamager.crit_chance",0.0)
