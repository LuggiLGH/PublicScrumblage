extends Area2D
var team
var timer:float=0.0
var strength = 1
var str
func _ready():
	await STimer.delay(4.0)
	queue_free()

func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	timer+=delta
	if timer>0.5:
		timer=0.0
		heal()


func heal():
	var bodies = get_overlapping_bodies()
	for i in bodies:
		if !i is BallBodyBase:
			continue
		if i.team == team:
			if i.is_in_group("Main"):
				StatusEffectManager.set_effect(i,"HEALING",max(1,int(str*0.35)))
		else:
			StatusEffectManager.set_effect(i,"TOXIC",max(1,int(str*0.35)))
