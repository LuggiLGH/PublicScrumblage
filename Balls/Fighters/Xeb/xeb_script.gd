extends BehaviourScript

var vision_list:Dictionary={}
var gain_rate=60
var lose_rate=20
var throw_target=null
func _ready():
	super()
	%MeterManager.meter_full.connect(ability)
	%TCount.text=str(ammo_count)
	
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
		var note=spawn_thing(load("res://Balls/Fighters/Xeb/note_orbiter.tscn"),false)
		%MusicNoteOrbiter.add_orbit_thing(note)

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	sc.set_base_stat("Hitbox.active",throwing==false and ammo_count>0)
	%ThrowAnim.speed_scale=1.0+pow(clampf(ammo_count/6.0,0,1),1.5)*2
	if throw_target==null:
		if ammo_count==0:
			return
		throwing=false
		var vlist=%Vision.get_overlapping_bodies()
		for i in vlist:
			if invalid(i):
				continue
			if !vision_list.has(i):
				vision_list[i]=delta*gain_rate
				i.tree_exiting.connect(func x(i):vision_list.erase(i))
			else:
				vision_list[i]+=delta*gain_rate
		
		for i in vision_list:
			if !is_instance_valid(i) or invalid(i):
				vision_list.erase(i)

				continue
			vision_list[i]-=delta*lose_rate
			if vision_list[i]>=100:
				throw_target=i
				i.tree_exiting.connect(clear_target)
			if vision_list[i]<=0.0:
				vision_list.erase(i)
		
		
		if vision_list.is_empty():
			%VRotater.rotation=lerp_angle(%VRotater.rotation,%WeaponRotater.rotation,10*delta)
		else:
			var highest=null
			var highest_val=0
			for i in vision_list:
				if invalid(i):
					continue
				if vision_list[i]>highest_val:
					
					
					highest=i
					highest_val=vision_list[i]
			%AimVFX.modulate.a = clamp(highest_val/100.0,0,1)
			%ProgressLabel.text = str(int(clamp(highest_val,0,100)))+"%"
			var target_dir=ball.global_position.direction_to(highest.global_position).angle()
			%VRotater.rotation=lerp_angle(%VRotater.rotation,target_dir,(3+10*pow(clampf(highest_val/100.0,0,1),2))*delta)
	else:
		if invalid(throw_target):
			throwing=false
			return
		%AimVFX.modulate.a = 0
		#%VRotater.visible=false
		var target_dir=ball.global_position.direction_to(throw_target.global_position).angle()
		%VRotater.rotation=lerp_angle(%VRotater.rotation,target_dir,17*delta)
		%WeaponRotater.rotation=lerp_angle(%WeaponRotater.rotation,%VRotater.rotation,100*delta)
		if throwing==false:
			if ammo_count>0:
				throw_trident()
func invalid(i):
	if !is_instance_valid(i):
		return true
	return !i is BallBodyBase or i.team==ball.team or !i.is_in_group("Main") or i.is_in_group("Invisible") or i.is_in_group("Petrified")
		
func throw_trident():
	%ThrowAnim.play("Throw")
	%ThrowAnim.seek(0)
	throwing=true
	sc.set_base_stat("Ball.velocity",300)
	
var throwing=false
var ammo_count=1:
	set(val):
		ammo_count = val
		#%CustomMood.trigger_chance= 0.5 if ammo_count==0 else 0.2
			#

func collect_trident():
	ammo_count+=1
	%TCount.text=str(ammo_count)
	if throwing==false:
		%HeldWeapon.visible=true

func trident_thrown():
	
	sc.set_base_stat("Ball.velocity",600)
	throwing=false
	if throw_target==null:
		vision_list.clear()
		return
	var tri=spawn_thing(load("res://Balls/Fighters/Xeb/XebTrdnt.tscn"))
	tri.set_velocity(3500*%WeaponRotater.vec_dir())
	tri.global_position=%ThrowMark.global_position
	tri.get_node("Visuals").rotation = %WeaponRotater.rotation
	ball.add_velocity(-%WeaponRotater.vec_dir()*500)
	ammo_count-=1
	SoundQueue.play("res://Balls/Fighters/Xeb/trident.wav",1,3)
	
	%TCount.text=str(ammo_count)
	if ammo_count<=0:
		throw_target.disconnect("tree_exiting",clear_target)
		throw_target=null
		vision_list.clear()
	else:
		%HeldWeapon.visible=true

func clear_target(i):
	throw_target=null
	
	
