extends BehaviourScript
@onready var animation = $"../AnimationPlayer"
@onready var levi = $"../Sprite2D"
@onready var audio = $"../Audio"
func _ready():
	check_the_fit()

func delete():
	ball.queue_free()

func check_the_fit():
	match Global.skin_mode:
		"OCWA":
			levi.texture = load("res://Balls/Fighters/Annie/ACADEMY/levSumm_academy.png")
			audio.stream = load("res://Balls/Fighters/Annie/SFX/truckkunSummoned.ogg")
		"OCWO":
			levi.texture = load("res://Balls/Fighters/Annie/OFFICE/leviathan_dark_office.png")
		"Halloween":
			levi.texture = load("res://Balls/Fighters/Annie/HALLOWEEN/levwip_halloween.png")

func shakes_in_my_boots():
	for i in 3:
		Global.quake_trigger.emit(2)
		await delay(0.25)
