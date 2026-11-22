extends Control
@onready var main: VSBase = $"../.."
@onready var team_2_wins: Label = $Team2Wins

@onready var team_1_wins: Label = $Team1Wins

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible=main.best_of!=1
	RoundSystem.score_updated.connect(score_update)
	score_update()

func score_update():
	team_1_wins.text = str(RoundSystem.team_1_score)
	team_2_wins.text = str(RoundSystem.team_2_score)
