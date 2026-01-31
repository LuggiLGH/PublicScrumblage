extends Camera2D


func _ready():
	EventManager.critted.connect(critshake)
	original_position = position
	EventManager.match_end.connect(critshake)
	await get_tree().create_timer(3).timeout
	EventManager.round_start.emit()
	
	
func critshake(thing):
	add_quake(1.0)
	$"../AudioStreamPlayer2D".play()
	$Sprite2D.visible=true
	
@export var max_offset :float= 12.0   

var quake := 0.0
var original_position: Vector2


func add_quake(amount: float):
	quake = max(quake, amount)

func _physics_process(delta):
	if quake <= 0.0:
		position = original_position
		$Sprite2D.visible=false
		return

	var offset = Vector2(randf_range(-1.0, 1.0),randf_range(-1.0, 1.0)) * max_offset*min(quake,1.5)

	position = original_position + offset

	quake = max(quake - delta*5, 0.0)
