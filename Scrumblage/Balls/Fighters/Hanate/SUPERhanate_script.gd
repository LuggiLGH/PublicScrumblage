extends "res://Balls/Fighters/Hanate/hanate_script.gd"

func _ready():
	super()
	maxed = true
	
func charge():
	health_manager.add_overhealth(max_stacks)
	super()

func lazer_sound():
	SoundQueue.play("uid://cku5keh4epjx2", 1, 0.8)
	lazer_start.play()
	await lazer_start.finished
	if lazering:
		lazer_loop.play()

func lazer_end():
	super()
	lazer_start.stop()
	
func scale(meter_scale: float) -> void:
	meter_gain(meter_scale)
	
	SoundQueue.play("uid://djkl8sbadet4j",randf_range(1.14, 1.22),0.2)
	%EnergyGather.emitting = true
	%GatherShine.emitting = true
	
	partial_scale_hits = 0
	# Gain meter when hitting an opponent
	
	if initial_team != ball.team:
		return
