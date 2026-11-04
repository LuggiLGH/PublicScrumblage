extends "res://Balls/Fighters/Xeb/xeb_script.gd"

func _ready():
	sc=ball.stat_controller
	sc.stat_changed.connect(update_stats)
	sc.add_alias("BehaviourScript.behaviour_active", "BehaviourScript.behaviour_active")
	sc.set_base_stat("BehaviourScript.behaviour_active",true)
	EventManager._successfully_damaged_.connect(hit_process)
	ball.tree_exiting.connect(clear_list)
	ball.set_skin.connect(update_skin)
	
	%MeterManager.meter_full.connect(ability)

func ability():
	%MeterManager.clear_meter()
	collect_trident()
	HitstopManager.set_histop(0.5)
	$"../Visuals/Default".set_visual("Song")
	%GPUParticles2D.emitting=true
	var sfx = "res://Balls/Fighters/Xeb/Xeb_Sing_1.wav"
	var val =randf()
	if val>0.6:
		sfx = "res://Balls/Fighters/Xeb/Xeb_Sing_2.wav"
	elif val>0.3:
		sfx = "res://Balls/Fighters/Xeb/Xeb_Sing_3.wav"
	SoundQueue.play(sfx)
	await HitstopManager.resume
	$"../Visuals/Default".set_visual("Default")
	var count=ammo_count
	while count>0:
		count-=1
		var note=spawn_thing(load("res://Balls/Fighters/Tsumi/CloneXeb/note_orbiter.tscn"),false)
		%MusicNoteOrbiter.add_orbit_thing(note)

func collect_trident():
	ammo_count+=1
	if throwing==false:
		%HeldWeapon.visible=true

func trident_thrown():
	
	sc.set_base_stat("Ball.velocity",600)
	throwing=false
	if throw_target==null:
		vision_list.clear()
		return
	var tri=spawn_thing(load("res://Balls/Fighters/Tsumi/CloneXeb/XebTrdnt.tscn"))
	tri.set_velocity(3500*%WeaponRotater.vec_dir())
	tri.global_position=%ThrowMark.global_position
	tri.get_node("Visuals").rotation = %WeaponRotater.rotation
	ball.add_velocity(-%WeaponRotater.vec_dir()*500)
	ammo_count-=1
	SoundQueue.play("res://Balls/Fighters/Xeb/trident.wav",1,3)
	
	if ammo_count<=0:
		throw_target.disconnect("tree_exiting",clear_target)
		throw_target=null
		vision_list.clear()
	else:
		%HeldWeapon.visible=true
