extends "res://Balls/Fighters/Thong/thong_script.gd"


func _ready():
	super()
	gain_meter_rate = 15
	lost_meter_rate = 50
	
func kiss(b:BallBodyBase):
	kiss_cd=2.0
	HitstopManager.set_histop(0.2)
	SoundQueue.play("res://Sounds/kiss-sfx.wav")
	
	var kiss_sprite=Sprite2D.new()
	
	kiss_sprite.texture=load("res://Balls/Fighters/Tsumi/CloneThong/orbkiss.png")
	if b.get_node("Visuals")!=null:
		b.get_node("Visuals").add_child(kiss_sprite)
		var random_dir = Vector2.RIGHT.rotated(randf() * TAU)
		var random_dist = sqrt(randf()) * 60
		var offset = random_dir * random_dist
		kiss_sprite.position=offset
		kiss_sprite.rotation = deg_to_rad(randf_range(-25, 25))
	
	if b.scene_file_path=="res://Balls/Fighters/Phil/ball_phil.tscn":
		b.data_transfer.emit({"ID":"KISSED"})
		kiss_sprite.position=Vector2(50,40)
	await HitstopManager.resume
	
	return


func kiss_check(b:BallBodyBase):
	if !behaviour_active or kiss_cd>0.0:
		return
	if kiss_ignore.has(b) or( !b.is_in_group("Main") and !b.is_in_group("Minion")):
		return
	var chance=0.2
	if active:
		chance*=2
	if randf()<chance:
		kiss(b)

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var critcheck = data["CRIT"]
	if attacker==ball:
		var strength=1
		kiss_cd-=0.5
		if critcheck:
			strength=2
		StatusEffectManager.set_effect(ball,victim,"ELECTRO",strength)
		
		if victim.is_in_group("AntiInteract"):
			return
		
		if !active:
			return
		else:
			var mul=victim.get_value_scale()
				
	elif victim==ball:
		kiss_cd+=1.0
		
