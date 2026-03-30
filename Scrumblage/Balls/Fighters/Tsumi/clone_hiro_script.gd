extends "res://Balls/Fighters/Hiro/hiro_script.gd"

func level_up():
	sc.set_base_stat("WeaponHolder.scale",Vector2(1.85,1.85))
	sc.set_base_stat("HitboxDamager.damage",3)
	sc.set_base_stat("HitboxDamager.crit_chance",0.0)
	sc.set_base_stat("HitboxDamager.self_knockback",0.0)
		
	sc.set_base_stat("Ball.bounce_speed_boost",420)
	sc.set_base_stat("Rotater.bounce_spin_boost",8)
	sc.set_base_stat("Rotater.rotation_rate",2)
	sc.set_base_stat("Rotater.normalizer_rate",11)
	sc.set_base_stat("ClashBouncer.cleave",true)
			
	sc.set_base_stat("Mood.trigger_chance",0.3)

	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/WeaponMax".visible=true

	
	
func _ready():
	fb_dmg=2
	super()
	await get_tree().process_frame
	level_up()
	fb_dmg=3
	
	
	
		
