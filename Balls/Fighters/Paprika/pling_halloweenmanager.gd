extends Node

@export var ball : BallBodyBase

func _ready() -> void:
	if ball.skin == "Halloween":
		ball.data_transfer.connect(transition_halloween)

func transition_halloween(data : Dictionary):
	if data["ID"] != "PAPRIKA_HALLOWEEN_CHANGE":
		return
	$"../../Visuals/HalloweenLaugh".emitting = true
	$"../../Visuals/Default/Default".texture = load("res://Balls/Fighters/Paprika/PaprikalingPChanLow.png")
	$"../../Visuals/Hurt/Hurt".texture = load("res://Balls/Fighters/Paprika/PaprikalingPChanLowHurt.png")
