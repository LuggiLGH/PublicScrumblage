extends Node
@onready var healing_zone = $"../HealingZone"
@onready var ball = $".."
var timer=0.0

func _physics_process(delta):
	timer+=delta
	if timer>0.65:
		timer=0.0
		heal()


func heal():
	
	var bodies = healing_zone.get_overlapping_bodies()
	for i in bodies:
		if i.team == ball.team and i.group=="Main":
			StatusEffectManager.create_effect(i,"HEALING",1)
