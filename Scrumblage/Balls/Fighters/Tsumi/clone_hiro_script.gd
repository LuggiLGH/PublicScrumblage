extends "res://Balls/Fighters/Hiro/hiro_script.gd"

func level_up():
	if level<3:
		SoundQueue.play("res://Sounds/chiptune-fx-level-up_G_minor.wav",1.2,0.8)
		HitstopManager.set_histop(0.25)
		level+=1
		if level==2:
			meter_manager.clear_meter()
			sc.set_base_stat("WeaponHolder.scale",Vector2(1.35,1.35))
			sc.set_base_stat("HitboxDamager.damage",2)
			sc.set_base_stat("HitboxDamager.crit_chance",0.0)
		
			sc.set_base_stat("Ball.bounce_speed_boost",380)
			sc.set_base_stat("Rotater.bounce_spin_boost",6)
			sc.set_base_stat("Rotater.rotation_rate",3.5)
			$GainHit.multiplier=3*level_scaler()
		if level==3:
			sc.set_base_stat("WeaponHolder.scale",Vector2(1.85,1.85))
			sc.set_base_stat("HitboxDamager.damage",4)
			sc.set_base_stat("HitboxDamager.crit_chance",0.0)
			sc.set_base_stat("HitboxDamager.self_knockback",400)
			sc.set_base_stat("HitboxDamager.self_knockback",0.0)
			$GainHit.multiplier=2*level_scaler()
			
		
			sc.set_base_stat("Ball.bounce_speed_boost",420)
			sc.set_base_stat("Rotater.bounce_spin_boost",9)
			sc.set_base_stat("Rotater.rotation_rate",2)
			sc.set_base_stat("Rotater.normalizer_rate",11)
			sc.set_base_stat("ClashBouncer.cleave",true)
			
			sc.set_base_stat("Mood.trigger_chance",0.3)
		
	$GainHurt.multiplier=level_scaler()*2
			
	
func level_scaler()->float:
	return 999
	
func _ready():
	fb_dmg=2
	f_res = load("res://Balls/Fighters/Tsumi/Clone_Fireball.tscn")
	super()
	
	sc.set_base_stat("HitboxDamager.crit_chance",0.0)
	

func mid_gain(area):
	return
	
	
