extends Node

@export var bscript : BehaviourScript
@export var health_manager : HealthManager
@export var halloween_player : AnimationPlayer
@export var ball : BallBodyBase

var triggered : bool = false

func _ready() -> void:
	health_manager.health_lost.connect(check_p_health)
	$"../../Visuals/HalloweenSpotlight".global_position = ball.global_position

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped or ball.skin != "Halloween":
		return
	
	$"../../Visuals/HalloweenSpotlight".global_position = lerp($"../../Visuals/HalloweenSpotlight".global_position, ball.global_position+Vector2(0,48), 0.15)

func check_p_health(health):
	if triggered or ball.skin != "Halloween":
		return
	if health <= 50:
		triggered = true
		await get_tree().physics_frame
		$"../../Visuals/Default".visible=true
		$"../../Visuals/Default".z_index = 1
		HitstopManager.set_histop(1.0)
		Global.quake_trigger.emit(1.5)
		halloween_player.play("transition")
		SoundQueue.play("res://Balls/Fighters/Paprika/heartbeat.wav", 1.0, 0.8)
		SoundQueue.play("res://Balls/Fighters/Paprika/stress_up_lv3.wav")
		await halloween_player.animation_finished
		Global.quake_trigger.emit(1.5)
		var transfer_data = {
			"ID":"PAPRIKA_HALLOWEEN_CHANGE"
		}
		for i in get_tree().get_nodes_in_group("Minion"):
			if i is RigidBody2D:
				i.data_transfer.emit(transfer_data)
		$"../../Visuals/Default".z_index = 0
