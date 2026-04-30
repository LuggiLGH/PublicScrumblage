extends Node2D

@onready var pack: Sprite2D = $Pack
@onready var bar: TextureProgressBar = $TextureProgressBar
@onready var area_2d: Area2D = $Pack/Area2D

@export var cooldown:float = 15
var cd:float=0.0

func _ready() -> void:
	pack.visible=false
	bar.value=0.0
	
func _process(delta: float) -> void:
	bar.rotation_degrees+=10*delta
	if HitstopManager.hitstopped:
		return
		
	if pack.visible:
		var overlaps = area_2d.get_overlapping_bodies()
		var b_overlaps = []
		for i in overlaps:
			if i is BallBodyBase and i.is_in_group("Main"):
				b_overlaps.append(i)
		if b_overlaps.size()>0:
			var closest = b_overlaps.pop_front()
			for i in b_overlaps:
				if global_position.distance_to(i.global_position)<global_position.distance_to(closest.global_position):
					closest=i
			StatusEffectManager.set_effect(closest,"INSTAHEAL",15)
			SoundQueue.play("res://Sounds/medkit.wav",1,0.7)
			cd=0.0
			pack.visible=false
	else:
		cd+=delta
		bar.value=cd/cooldown * 100.0
		
		if cd>cooldown:
			pack.visible=true
			
