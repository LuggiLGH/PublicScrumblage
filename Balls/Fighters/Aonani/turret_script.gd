extends BehaviourScript

@onready var rotater = $"../Rotater"

@export var max_length: float = 1500.0

var battery = 0.0
var max_battery = 1.6
var laser_active = false

var base_script

var rand_textures = [
	"res://Balls/Fighters/Aonani/Ao_Crystal_Piece.png",
	"res://Balls/Fighters/Aonani/Ao_Crystal_Piece_2.png",
	"res://Balls/Fighters/Aonani/Ao_Crystal_Piece_3.png",
	"res://Balls/Fighters/Aonani/Ao_Crystal_Piece_4.png",
]

var rand_textures_summer = [
	"res://Balls/Fighters/Aonani/Summer/Beach_Crystal_Piece.png",
	"res://Balls/Fighters/Aonani/Summer/Beach_Crystal_Piece_2.png",
	"res://Balls/Fighters/Aonani/Summer/Beach_Crystal_Piece_3.png",
	"res://Balls/Fighters/Aonani/Summer/Beach_Crystal_Piece_4.png"
]

func _ready():
	super()
	if ball.skin=="Default":
		$"../Visuals/Default/Default".texture = load(rand_textures.pick_random())
	elif ball.skin=="Summer":
		$"../Visuals/Default/Default".texture = load(rand_textures_summer.pick_random())
	elif ball.skin=="Halloween":
		$"../Visuals/Default/Default".texture = load("res://Balls/Fighters/Aonani/Halloween/Halloween_Crystal_Piece.png")
	

func lazer_fill():
	if battery==0.0:
		SoundQueue.play("res://Balls/Fighters/Aonani/crystal-bell-note-thin.wav")
	battery = max_battery
	set_lazer(true)

@onready var lazer: Line2D = $"../Rotater/WeaponHolder/Lazer"

func set_lazer(truefalse):
	lazer.lazer_active=true


func _process(delta):
	if HitstopManager.hitstopped:
		return
	
	if battery > 0.0:
		lazer.lazer_width = dynamic_width()
		battery -= delta
		if battery <= 0.0:
			lazer.lazer_active=false
			
			


	
func dynamic_width():
	return 35*pow(battery/max_battery,0.5) 
