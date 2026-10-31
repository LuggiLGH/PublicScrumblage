extends "res://Balls/Fighters/Jane/jane_script.gd"

@onready var default: Node2D = $"../Visuals/Default"

func switch_to_bat():
	default.set_visual("Invis")
	sc.set_base_stat("Hitbox.active",false)
	sc.set_base_stat("BatHitbox.active",true)
	%WeaponHitbox.visible=false
	%Batbox.visible=true
	sc.set_base_stat("BatHitboxDamager.crit_chance",1)
	sc.set_base_stat("Rotater.rotation_rate",6)
	sc.set_base_stat("Ball.velocity",850)
	

func switch_to_knife():
	default.set_visual("Default")
	sc.set_base_stat("Hitbox.active",true)
	sc.set_base_stat("BatHitbox.active",false)
	%WeaponHitbox.visible=true
	%Batbox.visible=false
	sc.set_base_stat("Rotater.rotation_rate",8.5)
	sc.set_base_stat("Ball.velocity",700)

func _ready():
	super()
	stab_gain=30
	unstealth_delay=1
	switch_to_knife()
	stealth_ended.connect(switch_to_knife)
	stealth_activated.connect(switch_to_bat)
	special_crit.connect(apply_stun)

func apply_stun(victim):
	StatusEffectManager.set_effect(ball,victim,"STUNNED",2.2)
	sc.set_base_stat("BatHitboxDamager.crit_chance",0)
