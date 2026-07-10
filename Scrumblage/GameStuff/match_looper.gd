extends Node

@export var loop_rounds : bool = false

func _ready() -> void:
	EventManager.winners.connect(check_winner)
	EventManager.round_time = 100.0
	get_tree().paused = false
	

func check_winner(winners):
	$"../AnimationPlayer".play("zip")
	if loop_rounds==false:
		return
	EventManager.winners.disconnect(check_winner)
	if !winners.is_empty():
		var winner = str(winners[0].name)
		for i in range(10):
			if winner.contains(str(i)):
				winner = winner.replace(str(i), "X")
		print(str(winner, " Wins (",winners[0].get_node("HealthManager").health,"HP left)"))
	else:
		print("Tie")
	if loop_rounds:
		get_tree().paused = true
		HitstopManager.clear_hitstop()
		HitstopManager.hitstopped=true
		get_tree().call_deferred("reload_current_scene")
