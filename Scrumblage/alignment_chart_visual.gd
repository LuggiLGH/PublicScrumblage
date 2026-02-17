@tool
extends TextureRect

@export var star_point:Control
@export var grid_value :Vector2=Vector2(0,0)
var chart_size:float

func _ready():
	chart_size=size.x/2.0

func _process(delta):
	if star_point == null:
		return
	grid_value=star_point.position/chart_size
	star_point.grid_value=grid_value
	update_chart_color()

func update_chart_color():
	# --- Normalize star position into -1 to 1 ---
	var x = star_point.position.x / chart_size
	var y = -star_point.position.y / chart_size

	x = clamp(x, -1.0, 1.0)
	y = clamp(y, -1.0, 1.0)

	# Strength in each axis
	var x_strength = abs(x)
	var y_strength = abs(y)

	var horiz_color = Color("222222ff")
	if x < 0:
		horiz_color = Color("00cf9e")
	else:
		horiz_color = Color("db1009")

	var vert_color = Color("f0dc02")
	if y < 0:
		vert_color = Color("1f1fed")
	else:
		vert_color = Color.YELLOW

	var blended = Color("222222ff")

	# Add horizontal influence
	blended = blended.lerp(horiz_color, x_strength)

	# Add vertical influence
	blended = blended.lerp(vert_color, y_strength)
	var max_val = max(blended.r, blended.g, blended.b)
	if max_val > 0:
		var factor = 1.0 + (1.0 - Vector2(x, y).length()) # boost near center
		blended.r = clamp(blended.r * factor, 0, 1)
		blended.g = clamp(blended.g * factor, 0, 1)
		blended.b = clamp(blended.b * factor, 0, 1)
	# Apply modulation
	modulate = blended
