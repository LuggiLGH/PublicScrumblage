extends Node2D
class_name VisualBody
@export var max_offset :float= 12.0   
@export var ball:BallBodyBase
var quake := 0.0
var original_position: Vector2
var stat_controller:StatController
var base_scale=Vector2(1,1)

func _ready():
	stat_controller=ball.stat_controller
	original_position = position
	stat_controller.stat_changed.connect(update_stats)
	stat_controller.set_base_stat("Visuals.scale",scale)
	ball.update_scale.connect(update_scale)

func update_stats(stat_name,new_val):
	match stat_name:
		"Visuals.scale":
			
			base_scale=new_val
			update_scale()
			
			


func update_scale():
	scale=ball.ball_scale*base_scale


func add_quake(amount: float):
	quake = max(quake, amount)

func _physics_process(delta):
	if quake <= 0.0:
		position = original_position
		return

	var offset = Vector2(randf_range(-1.0, 1.0),randf_range(-1.0, 1.0)) * max_offset*min(quake,1.5)

	position = original_position + offset

	quake = max(quake - delta*10, 0.0)
