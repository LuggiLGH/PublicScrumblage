extends Area2D
var team
var timer:float=0.0
var str=1
func _ready():
	var val = 0.5
	val = val + 0.075*str
	scale=Vector2(val,val)
	await STimer.delay(4.0)
	queue_free()

func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	timer+=delta
	if timer>0.125:
		timer=0.0
		heal()


func heal():
	var bodies = get_overlapping_bodies()
	for i in bodies:
		if !i is BallBodyBase:
			continue
		if i.team == team:
			if i.is_in_group("Main"):
				StatusEffectManager.set_effect(i,"HEALING",0.5)
		else:
			StatusEffectManager.set_effect(i,"TOXIC",0.5)
