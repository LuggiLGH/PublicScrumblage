extends VSBase

@export_category("Team 1")
@export var team1_name: String = "Team Red"
@export var team1_audio : AudioStream
@export var ball1a_res: Resource
@export var ball1b_res: Resource

@export_category("Team 2")
@export var team2_name: String = "Team Blue"
@export var team2_audio : AudioStream
@export var ball2a_res: Resource
@export var ball2b_res: Resource

var p1a: Dictionary = {}
var p1b: Dictionary = {}
var p2a: Dictionary = {}
var p2b: Dictionary = {}
var team_duration = 0.7

const TEAM = preload("uid://cwx5gfoly55ad")
const AND = preload("uid://csfd6l238pnnv")

@onready var spawnpos_1a = $Spawnpos1a
@onready var spawnpos_1b = $Spawnpos1b
@onready var spawnpos_2a = $Spawnpos2a
@onready var spawnpos_2b = $Spawnpos2b

@onready var vs_spawn_1a = $VS/VsSpawn1a
@onready var vs_spawn_1b = $VS/VsSpawn1b
@onready var vs_spawn_2a = $VS/VsSpawn2a
@onready var vs_spawn_2b = $VS/VsSpawn2b

# team data + quotes
@onready var team_dictionary: Node = $TeamDictionary # holds all available team data
const WIN_BUBBLE_TEAM = preload("uid://bg42ux7vs0uyj") 

func _ready():
	await loop_pause()
	Global.game_mode = Global.GAME_MODES.DUO
	EventManager.round_time = 123
	hor_offseter += 75
	offseter += 15
	Global.team_fight = true


	$VS.visible = true

	EventManager.won.connect(winner_display)

	setup_players()
	setup_stats()

	var arts = get_tree().get_nodes_in_group("SplashArt")
	setup_splash_arts(arts)
	setup_names(arts)
	setup_quotes()

	await intro_sequence()
	EventManager.start_round()


func setup_players():
	if ball1a_res:
		var b = ball1a_res.instantiate()
		b.global_position = spawnpos_1a.global_position
		add_child(b)
		b.set_team(1)
		p1a["BALL"] = b

	if ball1b_res:
		var b = ball1b_res.instantiate()
		b.global_position = spawnpos_1b.global_position
		add_child(b)
		b.set_team(1)
		p1b["BALL"] = b

	if ball2a_res:
		var b = ball2a_res.instantiate()
		b.global_position = spawnpos_2a.global_position
		add_child(b)
		b.set_team(2)
		p2a["BALL"] = b

	if ball2b_res:
		var b = ball2b_res.instantiate()
		b.global_position = spawnpos_2b.global_position
		add_child(b)
		b.set_team(2)
		p2b["BALL"] = b


func setup_stats():
	var counter := 0

	for i in get_tree().get_nodes_in_group("BStats"):
		i.get_node("DescriptionBox").visible = false

	for i in get_tree().get_nodes_in_group("BStats"):
		i.reparent(arena)
		i.scale = Vector2(1, 1) * 1.1
		i.global_position = b_stat_marker.global_position + Vector2(
			(counter / 2) * hor_offseter,
			floor(counter % 2) * offseter
		)
		counter += 1


func setup_splash_arts(arts):
	arts[0].reparent(flame_left)
	arts[1].reparent(flame_left)
	arts[2].reparent(flame_right)
	arts[3].reparent(flame_right)

	arts[0].rotation = -flame_left.rotation
	arts[1].rotation = -flame_left.rotation
	arts[2].rotation = -flame_right.rotation
	arts[3].rotation = -flame_right.rotation

	arts[0].global_position = vs_spawn_1a.global_position
	arts[1].global_position = vs_spawn_1b.global_position
	arts[2].global_position = vs_spawn_2a.global_position
	arts[3].global_position = vs_spawn_2b.global_position

	for art in arts:
		if art.alignment_chart:
			art.alignment_chart.queue_free()


func setup_names(arts):
	$VS/Left/SplashName.text = team1_name.to_upper()
	$VS/Right/SplashName.text = team2_name.to_upper()
	
	return


func setup_quotes():
	# check dictionary for the teamname set
	var team1_found : bool = false
	var team1_key : String = find_team_key(team1_name)
	
	var team2_found : bool = false
	var team2_key : String = find_team_key(team2_name)

	if team1_key != "":
		team1_found = true

	if team2_key != "":
		team2_found = true

	if team1_found:
		#print("team1 found, adding quote")
		var team_data = team_dictionary.teamData[team1_key]
		var team_quote : Node2D

		var lines = team_data["lines"]
		var line_amount : int = team_data["line_amount"]

		team_quote = WIN_BUBBLE_TEAM.instantiate()
		
		var line_nodes = [team_quote.get_node("Description"), team_quote.get_node("Description2")]
		
		if line_amount == 2:
			for i in range(line_amount):
				var line = lines[i]
				line_nodes[i].text = line["line"]
				line_nodes[i].modulate = team_data[line["color"]]
		elif line_amount > 2:
			for x in range(line_amount - 2): # add new nodes
				var new_line_node = line_nodes[0].duplicate()
				team_quote.add_child(new_line_node)
				line_nodes.append(new_line_node)
			# adjust team quote size and line positioning
			var box = team_quote.get_node("Box")
			box.scale.y = 2.683 + ((line_amount - 2) * 0.3) 
			for i in range(line_amount):
				var line = lines[i]
				if line_amount == 3:
					line_nodes[i].position = Vector2(-281.0, -187.0 + (i * 100.0))
				elif line_amount >= 4:
					line_nodes[i].position = Vector2(-281.0, -235.0 + (i * 105.0))
				line_nodes[i].text = line["line"]
				line_nodes[i].modulate = team_data[line["color"]]

		$WinQuoteRight.add_child(team_quote)
		quotes.append(team_quote)
		
	if team2_found: # there's prob be a better way to handle this , not sure tho :O
		#print("team2 found, adding quote")
		var team_data = team_dictionary.teamData[team2_key]
		var team_quote : Node2D

		var lines = team_data["lines"]
		var line_amount : int = team_data["line_amount"]

		team_quote = WIN_BUBBLE_TEAM.instantiate()
		
		var line_nodes = [team_quote.get_node("Description"), team_quote.get_node("Description2")]
		
		if line_amount == 2:
			for i in range(line_amount):
				var line = lines[i]
				line_nodes[i].text = line["line"]
				line_nodes[i].modulate = team_data[line["color"]]
		elif line_amount > 2:
			for x in range(line_amount - 2): # add new nodes
				var new_line_node = line_nodes[0].duplicate()
				team_quote.add_child(new_line_node)
				line_nodes.append(new_line_node)
			# adjust team quote size and line positioning
			var box = team_quote.get_node("Box")
			box.scale.y = 2.683 + ((line_amount - 2) * 0.3) 
			for i in range(line_amount):
				var line = lines[i]
				if line_amount == 3:
					line_nodes[i].position = Vector2(-281.0, -187.0 + (i * 100.0))
				elif line_amount >= 4:
					line_nodes[i].position = Vector2(-281.0, -235.0 + (i * 105.0))
				line_nodes[i].text = line["line"]
				line_nodes[i].modulate = team_data[line["color"]]

		$WinQuoteLeft.add_child(team_quote)
		quotes.append(team_quote)
	return

func find_team_key(team_name : String):
	if team_dictionary.teamData.has(team_name.to_upper()) || team_dictionary.teamData.has(team_name.to_upper().replace(" ", "")):
		return team_name.to_upper().replace(" ", "")
	elif team_dictionary.teamData.has(team_name.to_lower()) || team_dictionary.teamData.has(team_name.to_lower().replace(" ", "")):
		return team_name.to_lower().replace(" ", "")
	else:
		return ""

func intro_sequence():
	await get_tree().create_timer(0.2).timeout

	Global.quake_trigger.emit(1.8)
	SoundQueue.play("res://Sounds/SSBINTRO.mp3", 0.76, 0.6)

	await get_tree().create_timer(1.16).timeout

	var arts = get_tree().get_nodes_in_group("SplashArt")
	p1a["SFX_NAME"] = arts[0].name_sound
	p1b["SFX_NAME"] = arts[1].name_sound
	p2a["SFX_NAME"] = arts[2].name_sound
	p2b["SFX_NAME"] = arts[3].name_sound

	await sound_names()

	slide_out_and_back($VS/Left, $VS/Left.global_position + Vector2(-offsetter, 0))
	slide_out_and_back($VS/Right, $VS/Right.global_position + Vector2(offsetter, 0))

	sliding = true
	SoundQueue.play("res://Sounds/short-riser_125bpm.wav", 0.8, 0.8)

	await get_tree().create_timer(0.55).timeout
	sliding = false
	EventManager.start_music()

	await get_tree().create_timer(1.65).timeout


func sound_names():

	await team1_name_sfx()

	audio_stream_player.stream = VERSUS
	audio_stream_player.play()
	await get_tree().create_timer(1).timeout

	await team2_name_sfx()

func team1_name_sfx():
	if team1_audio:
		audio_stream_player.stream = TEAM
		audio_stream_player.play()
		await get_tree().create_timer(team_duration).timeout
		
		audio_stream_player.stream = team1_audio
		audio_stream_player.play()
		await get_tree().create_timer(1.2).timeout
	else:
		audio_stream_player.stream = p1a["SFX_NAME"]
		audio_stream_player.play()
		await get_tree().create_timer(0.8).timeout
		
		audio_stream_player.stream = AND
		audio_stream_player.play()
		await get_tree().create_timer(0.45).timeout
		
		audio_stream_player.stream = p1b["SFX_NAME"]
		audio_stream_player.play()
		await get_tree().create_timer(1.1).timeout
	

func team2_name_sfx():
	if team2_audio:
		audio_stream_player.stream = TEAM
		audio_stream_player.play()
		await get_tree().create_timer(team_duration).timeout
		
		audio_stream_player.stream = team2_audio
		audio_stream_player.play()
		await get_tree().create_timer(1.2).timeout
	else:
		audio_stream_player.stream = p2a["SFX_NAME"]
		audio_stream_player.play()
		await get_tree().create_timer(0.8).timeout
		
		audio_stream_player.stream = AND
		audio_stream_player.play()
		await get_tree().create_timer(0.45).timeout

		audio_stream_player.stream = p2b["SFX_NAME"]
		audio_stream_player.play()
		await get_tree().create_timer(1.1).timeout

	
	

func winner_audio(p):
	if p==1:
		await team1_name_sfx()
	else:
		await team2_name_sfx()
		
	audio_stream_player.stream = TTS_WINS
	audio_stream_player.play()


func winner_display():
	$VS/Left/FlameLeft/VS.visible = false
	$VS/Right/FlameRight/VS.visible = false

	SoundQueue.play("res://Sounds/victory-sound_130bpm_F_major.wav", 1, 0.7)

	await get_tree().create_timer(0.8).timeout
	EventManager.win_stinger()
	await get_tree().create_timer(2.65).timeout

	var nodes = get_tree().get_nodes_in_group("Main")
	var winner = get_winner(nodes)
	var delay = 0.85

	vs.winner_display(winner)
	if winner == null:
		audio_stream_player.stream = TIE
		audio_stream_player.play()

	elif is_p1_winner(winner):
		$VS/Left.visible = true

		var tween = get_tree().create_tween()
		tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).tween_property($VS/Left, "global_position", $VS/Left.global_position + Vector2(offsetter, 0), delay)

		await get_tree().create_timer(1.1).timeout
		SoundQueue.play("res://Sounds/children-yay-sfx.wav", 1, 0.5)
		await get_tree().create_timer(1.5).timeout
		winner_audio(1)

	elif is_p2_winner(winner):
		$VS/Right.visible = true

		var tween = get_tree().create_tween()
		tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).tween_property($VS/Right, "global_position", $VS/Right.global_position + Vector2(-offsetter, 0), delay)

		await get_tree().create_timer(1.1).timeout
		SoundQueue.play("res://Sounds/children-yay-sfx.wav", 1, 0.5)
		await get_tree().create_timer(1.5).timeout
		winner_audio(2)

	await get_tree().create_timer(3.4).timeout
	Global.art_showcase.emit()


func is_p1_winner(winner):
	return winner == p1a.get("BALL") or winner == p1b.get("BALL")

func is_p2_winner(winner):
	return winner == p2a.get("BALL") or winner == p2b.get("BALL")
