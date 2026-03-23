extends Node2D
@export var ball1_res:Resource
@export var ball2_res:Resource
@onready var spawnpos_1 = $Spawnpos1
@onready var spawnpos_2 = $Spawnpos2
@onready var b_stat_marker = $BStatMarker
@onready var vs_spawn_1 = $VS/VsSpawn1
@onready var vs_spawn_2 = $VS/VsSpawn2

const VERSUS = preload("uid://ckm5fu7oe6brp")
var sliding=false
const TTS_WINS = preload("uid://d0xydcb1x07ug")

var offseter:float=150.0
var hor_offseter:float = 652
var quotes = []

var p1:Dictionary={}
var p2:Dictionary={}

var offsetter = 1000
const TIE = preload("uid://bw808d18mlm0")

func winner_display():
	$VS/Left/FlameLeft/VS.visible=false
	SoundQueue.play("res://Sounds/victory-sound_130bpm_F_major.wav",1,0.7)
	await get_tree().create_timer(1.65).timeout
	SoundQueue.play("res://Sounds/children-yay-sfx.wav",1,0.7)
	await get_tree().process_frame
	var nodes = get_tree().get_nodes_in_group("Main")

	var delay = 0.85
	var winner = nodes.front()
	$Winner.visible=true
	$Winner.modulate.a=0.0
	var wtween = get_tree().create_tween()
	wtween.tween_property($Winner, "modulate:a", 1.0, delay).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	
	if winner == null:
		$Winner/Label.text="TIE"
		audio_stream_player.stream=TIE
		audio_stream_player.play()
		
	elif winner == p1["BALL"]:
		$VS/Left.visible=true
		#quotes[0].fade_in()
		var tween = get_tree().create_tween()
		tween.tween_property($VS/Left, "global_position", $VS/Left.global_position+Vector2(offsetter,0), delay).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		await get_tree().create_timer(1.65).timeout
		winner_audio(p1)
		
	elif winner == p2["BALL"]:
		$VS/Right.visible=true
		#quotes[1].fade_in()
		var tween = get_tree().create_tween()
		tween.tween_property($VS/Right, "global_position", $VS/Right.global_position+Vector2(-offsetter,0), delay).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		await get_tree().create_timer(1.65).timeout
		winner_audio(p2)
	
	
func winner_audio(p):
	audio_stream_player.stream=p["SFX_NAME"]
	audio_stream_player.play()
	await get_tree().create_timer(1).timeout
	audio_stream_player.stream=TTS_WINS
	audio_stream_player.play()


func _ready():
	
	
	$VS.visible=true
	$Winner.visible=false
	EventManager.won.connect(winner_display)
	if ball1_res:
		var b1=ball1_res.instantiate()
		b1.global_position=spawnpos_1.global_position
		add_child(b1)
		b1.set_team(1)
		p1["BALL"]=b1
	if ball2_res:
		var b2=ball2_res.instantiate()
		b2.global_position=spawnpos_2.global_position
		add_child(b2)
		b2.set_team(2)
		p2["BALL"]=b2
	
	var counter:int=0
	for i in get_tree().get_nodes_in_group("BStats"):
		i.position=b_stat_marker.position+Vector2(counter%2*hor_offseter,floor(counter/2)*offseter)
		counter+=1
	
	quotes = get_tree().get_nodes_in_group("WinQuote")
	quotes[0].global_position=$WinQuoteRight.global_position
	#quotes[0].visible=false
	quotes[0].right_win.visible=false
	
	quotes[1].global_position=$WinQuoteLeft.global_position
	#quotes[1].visible=false
	quotes[1].left_win.visible=false
	
	var arts =get_tree().get_nodes_in_group("SplashArt")
	
	$VS/Left/SplashName.text=arts[0].name_text.to_upper()
	$VS/Right/SplashName.text=arts[1].name_text.to_upper()
	
	arts[0].reparent(flame_left)
	arts[1].reparent(flame_right)
	arts[0].rotation=-flame_left.rotation
	arts[1].rotation=-flame_right.rotation
	arts[0].global_position=vs_spawn_1.global_position
	arts[1].global_position=vs_spawn_2.global_position
	
	
	arts[0].alignment_chart.global_position= $VS/Left/ACMarker.global_position
	arts[1].alignment_chart.global_position= $VS/Right/ACMarker.global_position
	await get_tree().create_timer(0.2).timeout
	
	$Camera2D.add_quake(1.8)
	SoundQueue.play("res://Sounds/SSBINTRO.mp3",0.76,0.6)
	
	await get_tree().create_timer(1.16).timeout
	p1["SFX_NAME"]=arts[0].name_sound
	p2["SFX_NAME"]=arts[1].name_sound
	sound_names(arts[0].name_sound,arts[1].name_sound)
	
	arts[0].alignment_chart.visual_effect()
	arts[1].alignment_chart.visual_effect()
	
	await get_tree().create_timer(0.825).timeout
	slide_out_and_back($VS/Left,$VS/Left.global_position+Vector2(-offsetter,0))
	slide_out_and_back($VS/Right,$VS/Right.global_position+Vector2(offsetter,0))
	
	await get_tree().create_timer(2).timeout
	sliding=true
	
	SoundQueue.play("res://Sounds/short-riser_125bpm.wav",0.8,0.8)
	await get_tree().create_timer(0.55).timeout
	sliding=false
	MusicManager.play_music(load("res://Music/hit it.mp3"),1.0,true)
	await get_tree().create_timer(1.65).timeout
	
	EventManager.start_round()
	

func _process(delta):
	if !sliding:
		return
	$Camera2D.add_quake(3)

func slide_out_and_back(node, a: Vector2) -> void:
	node.visible = true

	var tween = get_tree().create_tween()
	tween.tween_interval(2.3)
	tween.tween_property(node, "global_position", a, 0.65).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tween.tween_callback(func(): node.visible = false)

func sound_names(s1,s2):
	audio_stream_player.stream=s1
	audio_stream_player.play()
	await get_tree().create_timer(1).timeout
	
	audio_stream_player.stream=VERSUS
	audio_stream_player.play()
	
	await get_tree().create_timer(1).timeout
	
	audio_stream_player.stream=s2
	audio_stream_player.play()
	
@onready var audio_stream_player = $VS/AudioStreamPlayer

@onready var flame_left = $VS/Left/FlameLeft
@onready var flame_right = $VS/Right/FlameRight
