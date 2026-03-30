extends Sprite2D


func _ready():
	visible=false
	Global.s_move.connect(flash.unbind(2))
	
func flash():
	visible=true
	await get_tree().create_timer(0.5).timeout
	visible=false
