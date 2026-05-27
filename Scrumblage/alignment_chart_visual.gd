@tool
extends TextureRect

@export var star_point: Control
@export var grid_value: Vector2 = Vector2(0, 0)
var chart_size: float

func _ready():
	chart_size = size.x / 2.0

func _process(delta):
	if star_point == null:
		return
	
	grid_value = star_point.position/chart_size
	star_point.grid_value = grid_value
	update_chart_color()

func update_chart_color():
	var x = star_point.position.x/chart_size
	var y = -star_point.position.y/chart_size

	x = clamp(x, -1.0, 1.0)
	y = clamp(y, -1.0, 1.0)

	var x_strength = pow(abs(x), 1.2)
	var y_strength = pow(abs(y), 1.2)

	var horiz_color = Color("222222ff")
	if x < 0:
		horiz_color = Color("00dba8ff")
	else:
		horiz_color = Color("db1009")

	var vert_color = Color("f0dc02")
	if y < 0:
		vert_color = Color("1f1fed")
	else:
		vert_color = Color.YELLOW 

	var base = Color("222222ff")


	var total = x_strength + y_strength
	var blended: Color

	if total > 0:
		var wx = x_strength / total
		var wy = y_strength / total

		blended = base+(horiz_color - base) * wx + (vert_color - base) * wy
	else:
		blended = base
	var dist = Vector2(x, y).length()
	var factor = 1.0 + dist * (1.0 - dist)
	blended.r = clamp(blended.r * factor, 0, 1)
	blended.g = clamp(blended.g * factor, 0, 1)
	blended.b = clamp(blended.b * factor, 0, 1)

	modulate = blended
