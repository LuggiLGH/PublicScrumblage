extends "res://Balls/Fighters/Mandalyn/mandalyn_script.gd"


func _ready():
	super()
	max_stack = 5
	g_meter=30
	l_meter=50

	stacks=1
	update_scale()
	$"../Rotater/WeaponHolder/WeaponHitbox/WeaponVisual/Weapon/Count".text=str(int(stacks))
	$"../FistBall/FistBall/Visuals/Count".text=str(int(stacks))
