extends Area2D
var team
var timer:float=0.0
var strength = 1
var str
func _ready():
	await STimer.delay(5.0)
	queue_free()

func _physics_process(delta):
	timer+=delta
	if timer>0.35:
		timer=0.0
		heal()


func heal():
	var bodies = get_overlapping_bodies()
	for i in bodies:
		if !i is BallBodyBase:
			continue
		if i.team == team:
			StatusEffectManager.set_effect(i,"HEALING",max(1,int(str*0.35)))
		else:
			StatusEffectManager.set_effect(i,"BURNING",max(1,int(str*0.35)))
