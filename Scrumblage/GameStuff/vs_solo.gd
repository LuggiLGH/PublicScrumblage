extends Control
@onready var community_art: TextureRect = $CommunityArt

func _ready() -> void:
	Global.credit_scroller.connect(slide_winner)
	Global.art_showcase.connect(art_showcase)
	if community_art:
		community_art.modulate.a =0.0
	
func slide_winner():
	var cs = get_node("CreditScroller")
	if cs != null:
		cs.roll()
	
func art_showcase():
	if !community_art:
		return
	var tween =create_tween()
	tween.tween_property(community_art,"modulate:a",1.0,1)
	$GPUParticles2D.emitting=true
	SoundQueue.play("res://Sounds/fettisfx.wav")
