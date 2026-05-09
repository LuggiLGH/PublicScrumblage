extends PointLight2D

var lightStrength = 0
signal empty

func _process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	if lightStrength > 0:
		lightStrength -= delta*20
		if lightStrength<=0:
			empty.emit()
	energy = 0.35 * pow(strengthRatio(),3)

func addStrength(val):
	lightStrength = min(val + lightStrength,100)

func strengthRatio():
	return lightStrength/100

func clearStrength():
	lightStrength = 0
	empty.emit()
