extends "res://Balls/Fighters/Jane/jane_script.gd"


func switch_to_bat():
	sc.set_base_stat("Hitbox.active",false)
	sc.set_base_stat("BatHitbox.active",true)
	%WeaponHitbox.visible=false
	%Batbox.visible=true
	sc.set_base_stat("BatHitboxDamager.crit_chance",1)
	

func switch_to_knife():
	sc.set_base_stat("Hitbox.active",true)
	sc.set_base_stat("BatHitbox.active",false)
	%WeaponHitbox.visible=true
	%Batbox.visible=false

func _ready():
	super()
	stab_gain=30
	unstealth_delay=1.2
	switch_to_knife()
	stealth_ended.connect(switch_to_knife)
	stealth_activated.connect(switch_to_bat)
	special_crit.connect(apply_stun)

func apply_stun(victim):
	StatusEffectManager.set_effect(ball,victim,"STUNNED",2.5)
	sc.set_base_stat("BatHitboxDamager.crit_chance",0)
