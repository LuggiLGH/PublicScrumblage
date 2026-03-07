extends Node2D

@export var ball1a_res:Resource
@export var ball1b_res:Resource
@export var ball2a_res:Resource
@export var ball2b_res:Resource

@onready var spawnpos_1a = $Spawnpos1a
@onready var spawnpos_1b = $Spawnpos1b
@onready var spawnpos_2a = $Spawnpos2a
@onready var spawnpos_2b = $Spawnpos2b

@onready var b_stat_marker = $BStatMarker

@onready var vs_spawn_1a = $VS/VsSpawn1a
@onready var vs_spawn_1b = $VS/VsSpawn1b
@onready var vs_spawn_2a = $VS/VsSpawn2a
@onready var vs_spawn_2b = $VS/VsSpawn2b

const VERSUS = preload("uid://ckm5fu7oe6brp")
var sliding=false
const TTS_WINS = preload("uid://d0xydcb1x07ug")

var offseter:float=134
var hor_offseter:float = 652

var p1a:Dictionary={}
var p1b:Dictionary={}
var p2a:Dictionary={}
var p2b:Dictionary={}

var offsetter = 1000
const TIE = preload("uid://bw808d18mlm0")

func winner_display():
	$VS/Left/FlameLeft/VS.visible=false
	SoundQueue.play("res://Sounds/victory-sound_130bpm_F_major.wav",1,0.7)
	await get_tree().create_timer(1.65).timeout
	SoundQueue.play("res://Sounds/children-yay-sfx.wav",1,0.7)
	var nodes = get_tree().get_nodes_in_group("Main")
	if nodes.size()<=0:
		return
	var delay = 0.85
	var winner = nodes.front()
	$Winner.visible=true
	$Winner.modulate.a=0.0
	var wtween = get_tree().create_tween()
	wtween.tween_property($Winner, "modulate:a", 1.0, delay).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	
	if winner == p1a["BALL"] or winner == p1b["BALL"]:
		$VS/Left.visible=true
		var tween = get_tree().create_tween()
		tween.tween_property($VS/Left, "global_position", $VS/Left.global_position+Vector2(offsetter,0), delay).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		
		await get_tree().create_timer(1.65).timeout
		#winner_audio(p1)
		
	elif winner == p2a["BALL"] or winner == p2b["BALL"]:
		$VS/Right.visible=true
		var tween = get_tree().create_tween()
		tween.tween_property($VS/Right, "global_position", $VS/Right.global_position+Vector2(-offsetter,0), delay).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		
		await get_tree().create_timer(1.65).timeout
		#winner_audio(p2)
	
	else:
		print("Tie")
		$Winner/Label.text="TIE"
		audio_stream_player.stream=TIE
		audio_stream_player.play()
	
func winner_audio(p):
	audio_stream_player.stream=p["SFX_NAME"]
	audio_stream_player.play()
	await get_tree().create_timer(1).timeout
	audio_stream_player.stream=TTS_WINS
	audio_stream_player.play()


func _ready():
	$VS.visible=true
	Global.team_fight=true
	$Winner.visible=false
	EventManager.won.connect(winner_display)

	var b1a=ball1a_res.instantiate()
	b1a.global_position=spawnpos_1a.global_position
	add_child(b1a)
	b1a.set_team(1)
	p1a["BALL"]=b1a
	
	var b1b=ball1b_res.instantiate()
	b1b.global_position=spawnpos_1b.global_position
	add_child(b1b)
	b1b.set_team(1)
	p1b["BALL"]=b1b
	
	var b2a=ball2a_res.instantiate()
	b2a.global_position=spawnpos_2a.global_position
	add_child(b2a)
	b2a.set_team(2)
	p2a["BALL"]=b2a
	
	var b2b=ball2b_res.instantiate()
	b2b.global_position=spawnpos_2b.global_position
	add_child(b2b)
	b2b.set_team(2)
	p2b["BALL"]=b2b
	
	
	
	var counter:int=0
	for i in get_tree().get_nodes_in_group("BStats"):
		i.get_node("DescriptionBox").visible=false
		
	for i in get_tree().get_nodes_in_group("BStats"):
		i.position=b_stat_marker.position+Vector2(counter/2*hor_offseter,floor(counter%2)*offseter)
		counter+=1
	
	var arts =get_tree().get_nodes_in_group("SplashArt")
	
	for i in Global.team_names:
		if i.has(b1a.scene_file_path) and i.has(b1b.scene_file_path):
			$VS/Left/SplashName.text= Global.team_names[i].to_upper()
	
	for i in Global.team_names:
		if i.has(b2a.scene_file_path) and i.has(b2b.scene_file_path):
			$VS/Left/SplashName.text= Global.team_names[i].to_upper()
	
	#$VS/Right/SplashName.text=arts[1].name_text.to_upper()
	
	arts[0].reparent(flame_left)
	arts[1].reparent(flame_left)
	arts[2].reparent(flame_right)
	arts[3].reparent(flame_right)
	
	arts[0].rotation=-flame_left.rotation
	arts[1].rotation=-flame_left.rotation
	arts[2].rotation=-flame_right.rotation
	arts[3].rotation=-flame_right.rotation
	
	arts[0].global_position=vs_spawn_1a.global_position
	arts[1].global_position=vs_spawn_1b.global_position
	arts[2].global_position=vs_spawn_2a.global_position
	arts[3].global_position=vs_spawn_2b.global_position
	
	arts[0].alignment_chart.queue_free()
	arts[1].alignment_chart.queue_free()
	arts[2].alignment_chart.queue_free()
	arts[3].alignment_chart.queue_free()
	#arts[0].alignment_chart.global_position= $VS/Left/ACMarker.global_position
	#arts[1].alignment_chart.global_position= $VS/Right/ACMarker.global_position
	await get_tree().create_timer(0.2).timeout
	
	$Camera2D.add_quake(1.8)
	SoundQueue.play("res://Sounds/SSBINTRO.mp3",0.76,0.6)
	
	await get_tree().create_timer(1.16).timeout
	#p1a["SFX_NAME"]=arts[0].name_sound
	#p1b["SFX_NAME"]=arts[1].name_sound
	#p2a["SFX_NAME"]=arts[0].name_sound
	#p2b["SFX_NAME"]=arts[1].name_sound
	#sound_names(arts[0].name_sound,arts[1].name_sound)
	#
	#arts[0].alignment_chart.visual_effect()
	#arts[1].alignment_chart.visual_effect()
	#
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
	
	await get_tree().create_timer(0.8).timeout
	
	audio_stream_player.stream=s2
	audio_stream_player.play()
	
@onready var audio_stream_player = $VS/AudioStreamPlayer

@onready var flame_left = $VS/Left/FlameLeft
@onready var flame_right = $VS/Right/FlameRight
