extends "res://Balls/Fighters/Hyla/hyla_script.gd"


func _physics_process(delta):
	after_imager.active=stack>7


func gain_speed():
	set_stack(stack+1.5)
	update_scale()
	SoundQueue.play("res://Sounds/bounce-cartoon-boing-spring-sound-short_E.wav",0.85+0.5*scale_val(),0.1)
	
	
func update_scale():
	if stack==max_stack:
		sc.set_base_stat("ContactDamager.crit_chance",1.0)
		sc.set_base_stat("ContactDamager.crit_multiplier",1.0)
		sc.set_base_stat("ContactDamager.contact_damage",10)
		after_imager.delay = 0.01
	
	else:
		sc.set_base_stat("ContactDamager.crit_chance",0.0)
		sc.set_base_stat("ContactDamager.contact_damage",2+4*pow(scale_val(),1.5))
		after_imager.delay = 0.045
	sc.set_base_stat("Ball.normalizer_speed_up",25+155*scale_val())
	sc.set_base_stat("ContactDamager.knockback",0.5+400*scale_val())
	
	sc.set_base_stat("Ball.bounce_speed_boost",400+1600*scale_val())
	sc.set_base_stat("ContactDamager.hitstop_override",0.15+0.2*scale_val())

func activate():
	return
