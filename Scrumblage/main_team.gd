extends VSBase

@export var ball1a_res: Resource
@export var ball1b_res: Resource
@export var ball2a_res: Resource
@export var ball2b_res: Resource

@onready var spawnpos_1a = $Spawnpos1a
@onready var spawnpos_1b = $Spawnpos1b
@onready var spawnpos_2a = $Spawnpos2a
@onready var spawnpos_2b = $Spawnpos2b

@onready var vs_spawn_1a = $VS/VsSpawn1a
@onready var vs_spawn_1b = $VS/VsSpawn1b
@onready var vs_spawn_2a = $VS/VsSpawn2a
@onready var vs_spawn_2b = $VS/VsSpawn2b

var p1a: Dictionary = {}
var p1b: Dictionary = {}
var p2a: Dictionary = {}
var p2b: Dictionary = {}

func _ready():
	Global.team_fight = true
	
	$VS.visible = true
	$Winner.visible = false

	EventManager.won.connect(winner_display)

	setup_teams()
	setup_stats()
	
	var arts = get_tree().get_nodes_in_group("SplashArt")
	setup_splash_arts(arts)
	setup_names(arts)
	#setup_quotes()

	await intro_sequence()

	EventManager.start_round()
	
	
	
	
	

# -------------------------
# 🧠 TEAM SETUP
# -------------------------
func setup_teams():
	var b1a = ball1a_res.instantiate()
	b1a.global_position = spawnpos_1a.global_position
	add_child(b1a)
	b1a.set_team(1)
	p1a["BALL"] = b1a

	var b1b = ball1b_res.instantiate()
	b1b.global_position = spawnpos_1b.global_position
	add_child(b1b)
	b1b.set_team(1)
	p1b["BALL"] = b1b

	var b2a = ball2a_res.instantiate()
	b2a.global_position = spawnpos_2a.global_position
	add_child(b2a)
	b2a.set_team(2)
	p2a["BALL"] = b2a

	var b2b = ball2b_res.instantiate()
	b2b.global_position = spawnpos_2b.global_position
	add_child(b2b)
	b2b.set_team(2)
	p2b["BALL"] = b2b


# -------------------------
# 🏆 WINNER LOGIC (OVERRIDE)
# -------------------------
func is_p1_winner(winner):
	return winner == p1a.get("BALL") or winner == p1b.get("BALL")

func is_p2_winner(winner):
	return winner == p2a.get("BALL") or winner == p2b.get("BALL")


# -------------------------
# 🎨 SPLASH ART (OVERRIDE)
# -------------------------
func setup_splash_arts(arts):
	# Reparent (2 per side)
	arts[0].reparent(flame_left)
	arts[1].reparent(flame_left)
	arts[2].reparent(flame_right)
	arts[3].reparent(flame_right)

	# Match rotation
	arts[0].rotation = -flame_left.rotation
	arts[1].rotation = -flame_left.rotation
	arts[2].rotation = -flame_right.rotation
	arts[3].rotation = -flame_right.rotation

	# Position
	arts[0].global_position = vs_spawn_1a.global_position
	arts[1].global_position = vs_spawn_1b.global_position
	arts[2].global_position = vs_spawn_2a.global_position
	arts[3].global_position = vs_spawn_2b.global_position

	# Remove alignment charts (team mode doesn't use them)
	for art in arts:
		if art.alignment_chart:
			art.alignment_chart.queue_free()


# -------------------------
# 🏷️ TEAM NAMES (OVERRIDE)
# -------------------------
func setup_names(arts):
	for team in Global.team_names:
		if team.has(p1a["BALL"].scene_file_path) and team.has(p1b["BALL"].scene_file_path):
			$VS/Left/SplashName.text = Global.team_names[team].to_upper()

	for team in Global.team_names:
		if team.has(p2a["BALL"].scene_file_path) and team.has(p2b["BALL"].scene_file_path):
			$VS/Right/SplashName.text = Global.team_names[team].to_upper()


# -------------------------
# 📊 STAT LAYOUT (OVERRIDE)
# -------------------------
func setup_stats():
	var counter := 0

	for i in get_tree().get_nodes_in_group("BStats"):
		i.get_node("DescriptionBox").visible = false

	for i in get_tree().get_nodes_in_group("BStats"):
		i.position = b_stat_marker.position + Vector2(
			(counter / 2) * hor_offseter,
			floor(counter % 2) * offseter
		)
		counter += 1
