extends Area2D
var team
var timer:float=0.0
var str=1
var ball:BallBodyBase
func _ready():
	if ball.skin=="Summer":
		$Sprite2D.modulate=Color("ffffff8d")
	var val = 0.75
	val = val + 0.075*str
	scale=Vector2(val,val)
	await STimer.delay(4.0)
	queue_free()
	

func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	timer+=delta
	if timer>0.15:
		timer=0.0
		heal()


func heal():
	var bodies = get_overlapping_bodies()
	for i in bodies:
		if !i is BallBodyBase:
			continue
		if i.team == team:
			if i.is_in_group("Main"):
				StatusEffectManager.set_effect(ball,i,"HEALING",0.4)
		else:
			StatusEffectManager.set_effect(ball,i,"TOXIC",0.4)
