extends Node

signal hit
signal _successfully_damaged_
signal critted
signal match_end
signal critter

signal round_start
signal round_end

var round_time:float=99.0
var round_ongoing=false

func _ready():
	await get_tree().create_timer(5).timeout
	EventManager.round_start.emit()
	start_round()

func start_round():
	round_ongoing=true
	round_time=99.0

func _process(delta):
	if !round_ongoing:
		return
	round_time-=delta
	if round_time<=0.0:
		round_time=0.0
		round_end.emit()
		round_ongoing=false
		HitstopManager.set_histop(99999)
	
