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

func update_scale():
	var scl=0.4
	
	sc.set_base_stat("Ball.ball_scale",(1.3+scl*scaler()))
	
	aggressive.effect_offset=80*(1+scl*scaler())
	sc.set_base_stat("HitProcessor.damage_scale",1.0-0.65*scaler())
	#$"../StatsUI/BallStatDisplay/BattleBar/DMGREDUCE".text="DMG REDUCE: "+str(  int((0.65*scaler())*100)  ) + "%"

	if active:
		sc.set_base_stat("HitboxDamager.damage",ability_damage)
	else:
		
		sc.set_base_stat("HitboxDamager.damage",base_damage)
