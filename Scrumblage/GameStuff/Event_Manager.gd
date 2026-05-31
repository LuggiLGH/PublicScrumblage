## Global manager of event signals
## Hook up to it to trigger when things happen

extends Node
## Emitted when a hit occurs
signal hit

## Emitted after calculation when damage is applied
## This is what BS's HitProcessor connects to
signal _successfully_damaged_

## Emits when a crit occurs
signal critted

## Emits when a match ends
signal match_end

## Emits when someone critted
signal critter

## Emits when someone has a status applied
signal status_effected

## Emits to cause screen shake
signal shake

## Emits at round start, end, winning
signal round_start
signal round_end
signal won
signal winners

## Emits when a special move triggers
signal s_move

var round_time:float=99.0
var round_ongoing=false

signal round_set

func _ready() -> void:
	await get_tree().process_frame
	round_set.emit()
	

func process_death(ball:BallBodyBase):
	ball.queue_free()
	
	
func start_music():
	match Global.skin_mode:
		"Summer":
			MusicManager.play_music(load("res://Music/Beach Where OCs Go to Ball Lab2.mp3"), 1.0, true)
		"Default":
			MusicManager.play_music(load("res://Music/hit it.mp3"), 1.0, true)
		
func win_stinger():
	match Global.skin_mode:
		"Summer":
			SoundQueue.play("res://Music/Beach Where OCs Go to WIN.mp3", 1.0, 0.25)
		"Default":
			SoundQueue.play("res://Music/hit it win.mp3",1,0.7)
		

## Calls a special move effect to happen
## Zooms onto ball and displays a graphic
func special_move(ball:BallBodyBase,graphic:Texture=load("res://Assets/testgraphic.png"),sound:String="res://Balls/Fighters/Hiro/Special_Hiro.wav"):
	s_move.emit(ball.global_position,graphic)
	await get_tree().create_timer(0.65)
	if sound!="":
		SoundQueue.play(sound)
	
func start_round():
	EventManager.round_start.emit()
	round_ongoing=true
	
	
## Emits number of fighters
signal fighter_count_update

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
			
	fighter_count_update.emit(teams_count.size())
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
	
