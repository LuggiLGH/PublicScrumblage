extends "res://Balls/Effects/Combo/status_combo.gd"
@onready var rank_sss = $RankRoot/Holder/RankSSS
@onready var rank_ss = $RankRoot/Holder/RankSS
func _ready() -> void:
	max_level=7
func rank_up_sound():
	match current_rank:
		1:
			SoundQueue.play("res://Balls/Effects/Combo/demonic.mp3")
			PopUpManager.pop_text("DEMONIC",baller.global_position)
		2:
			SoundQueue.play("res://Balls/Effects/Combo/cathartic.mp3")
			PopUpManager.pop_text("CATHARTIC",baller.global_position)
		3:
			SoundQueue.play("res://Balls/Effects/Combo/BLOODY.mp3")
			PopUpManager.pop_text("BLOODY!",baller.global_position)
		4:
			SoundQueue.play("res://Balls/Effects/Combo/APOCALYTIC.mp3")
			PopUpManager.pop_text("APOCALYPTIC!!",baller.global_position)
		5:
			SoundQueue.play("res://Balls/Effects/Combo/SACRILEGIOUS.mp3")
			PopUpManager.pop_text("SACRILEGIOUS!!!",baller.global_position)
		
func update_rank_symbol():
	rank_sss.visible=current_rank==7
	rank_ss.visible=current_rank==6
	rank_s.visible=current_rank==5
	rank_a.visible=current_rank==4
	rank_b.visible=current_rank==3
	rank_c.visible=current_rank==2
	rank_d.visible=current_rank==1

func update_ranks_visuals():
	rank_s.value=progress
	rank_a.value=progress
	rank_b.value=progress
	rank_c.value=progress
	rank_d.value=progress
