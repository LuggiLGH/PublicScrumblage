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
	
	grid_value = star_point.position / chart_size
	star_point.grid_value = grid_value
	update_chart_color()

func update_chart_color():
	# --- Normalize star position into -1 to 1 ---
	var x = star_point.position.x / chart_size
	var y = -star_point.position.y / chart_size

	x = clamp(x, -1.0, 1.0)
	y = clamp(y, -1.0, 1.0)

	# Strength in each axis (slightly curved for nicer blending)
	var x_strength = pow(abs(x), 1.2)
	var y_strength = pow(abs(y), 1.2)

	# Directional colors
	var horiz_color = Color("222222ff")
	if x < 0:
		horiz_color = Color("00dba8ff") # left (teal)
	else:
		horiz_color = Color("db1009") # right (red)

	var vert_color = Color("f0dc02")
	if y < 0:
		vert_color = Color("1f1fed") # down (blue)
	else:
		vert_color = Color.YELLOW # up (yellow)

	# Base (center)
	var base = Color("222222ff")

	# --- Proper weighted blending (fixes diagonals) ---
	var total = x_strength + y_strength
	var blended: Color

	if total > 0:
		var wx = x_strength / total
		var wy = y_strength / total

		blended = base \
			+ (horiz_color - base) * wx \
			+ (vert_color - base) * wy
	else:
		blended = base

	# --- Center brightness boost ---
	var dist = Vector2(x, y).length()
	var factor = 1.0 + (1.0 - dist)
	blended.r = clamp(blended.r * factor, 0, 1)
	blended.g = clamp(blended.g * factor, 0, 1)
	blended.b = clamp(blended.b * factor, 0, 1)

	# Apply modulation
	modulate = blended
