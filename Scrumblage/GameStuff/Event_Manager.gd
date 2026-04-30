extends Node

signal hit
signal _successfully_damaged_
signal critted
signal match_end
signal critter
signal status_effected
signal shake
signal round_start
signal round_end
signal won
signal winners
signal s_move

var round_time:float=99.0
var round_ongoing=false



func special_move(ball:BallBodyBase,graphic:Texture=load("res://Assets/testgraphic.png"),sound:String="res://Balls/Fighters/Hiro/Special_Hiro.wav"):
	s_move.emit(ball.global_position,graphic)
	await get_tree().create_timer(0.65)
	if sound!="":
		SoundQueue.play(sound)
	
	
func start_round():
	EventManager.round_start.emit()
	round_ongoing=true
	round_time=99.0
	
func something_died():
	if !round_ongoing:
		return
	await get_tree().physics_frame
	var teams_count={}
	for i in get_tree().get_nodes_in_group("Main"):
		if teams_count.has(i.team):
			teams_count[i.team]+=1
		else:
			teams_count[i.team]=1
	if teams_count.keys().size()<=1:
		won.emit()
		winners.emit(get_tree().get_nodes_in_group("Main"))
		MusicManager.stop_music()
		round_ongoing=false
	
func _process(delta):
	if !round_ongoing or round_time<=0:
		return
	round_time-=delta
	if round_time<=0.0:
		round_time=0.0
		round_end.emit()
		HitstopManager.set_histop(99999)
		SoundQueue.play("res://Sounds/foul-short-wet-whistle-fx_C_minor.wav",1.2,1)
	
