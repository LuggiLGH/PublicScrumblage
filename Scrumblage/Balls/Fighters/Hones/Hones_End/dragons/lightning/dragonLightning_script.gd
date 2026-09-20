extends "res://Balls/Fighters/Hones/dragonLightning_script.gd"

func _ready():
	super()
	await delay(0.1)
	if install:
		sc.set_base_stat("HitboxDamager.damage", 8)
