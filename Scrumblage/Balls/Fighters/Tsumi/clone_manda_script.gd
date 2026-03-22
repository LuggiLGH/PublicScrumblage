extends "res://Balls/Fighters/Mandalyn/mandalyn_script.gd"


func _ready():
	super()
	
	g_meter=50
	l_meter=70

	stacks=3
	update_scale()
	$"../Rotater/WeaponHolder/WeaponHitbox/WeaponVisual/Weapon/Count".text=str(int(stacks))
	$"../FistBall/FistBall/Visuals/Count".text=str(int(stacks))

func increase_stack(val):
	return
