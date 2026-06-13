extends CanvasLayer
@onready var community_art: Control = $CommunityArt

var delay = 0.85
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

func winner_display(winner):
	$Winner.visible = true
	$Winner.modulate.a = 0.0
	var wtween = get_tree().create_tween()
	wtween.tween_property($Winner, "modulate:a", 1.0, delay).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	Global.credit_scroller.emit()
	if winner == null:
		$Winner/Label.text = "TIE"
