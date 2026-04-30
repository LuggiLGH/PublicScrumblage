extends Node
class_name HitProcessor
@export var immune:bool=false
@export var crit_immune:bool=false
@export var ball:BallBodyBase
@export var hitstop:float=0.15
@export var critstop:float=0.45
@export var damage_cap:float=999
@export var damage_scale:float=1.0
@export var knockback_scale:float=1.0
@export var hurt_sfx:String="res://Sounds/hurt_sfx.wav"
@export var mute_numbers:bool=false
@export var meter_scale:float=1.0
var negated_damage:float=0.0
var stat_controller:StatController
signal damaged
signal set_immune

func _ready():
	stat_controller=ball.stat_controller
	stat_controller.stat_changed.connect(update_stats)
	stat_controller.set_base_stat("HitProcessor.immune",immune)
	stat_controller.set_base_stat("HitProcessor.crit_immune",crit_immune)
	stat_controller.set_base_stat("HitProcessor.hitstop",hitstop)
	stat_controller.set_base_stat("HitProcessor.critstop",critstop)
	stat_controller.set_base_stat("HitProcessor.damage_scale",damage_scale)
	stat_controller.set_base_stat("HitProcessor.knockback_scale",knockback_scale)
	
	EventManager.round_end.connect(lock_health)
	
func lock_health():
	health_lock=true
	stat_controller.set_base_stat("HitProcessor.immune",true)
var health_lock=false
signal set_damage_scale
func update_stats(stat_name,new_val):
	match stat_name:
		"HitProcessor.immune":
			immune=new_val
			set_immune.emit(immune)
		"HitProcessor.crit_immune":
			crit_immune=new_val
		"HitProcessor.hitstop":
			hitstop=new_val
		"HitProcessor.critstop":
			critstop=new_val
		"HitProcessor.damage_scale":
			damage_scale=new_val
			set_damage_scale.emit(new_val)
		"HitProcessor.knockback_scale":
			knockback_scale=new_val
	

func hit_reg(data):
	if immune or health_lock:
		return
	negated_damage=0.0
	#print("RPCEOSS")
	#print(data)
	var victim=data.get("VICTIM",null)
	var attacker=data.get("ATTACKER",null)
	var dir = data.get("DIRECTION",null)
	var knockback = data.get("KNOCKBACK",-1.0)
	var self_knockback = data.get("SELF_KNOCKBACK",null)
	var crit_chance = data.get("CRIT_CHANCE",0.0)
	var crit_multiplier = data.get("CRIT_MULTIPLIER",null)
	var dmg = data.get("DAMAGE",0.0)
	var val_hitstop = data.get("HITSTOP_OVERRIDE",hitstop)
	var type = data.get("TYPE",[])
	var sfx = data.get("SFX","")
	var id = data.get("ID","")
	var mute_num = data.get("MUTE",false)
	var misc = data.get("MISC",{})
	var directional_strength = data.get("DIR_STRENGTH",1.0)
	var vfx_particle = data.get("VFX_PARTICLE",null)
	var vfx_particle_dir = data.get("VFX_PARTICLE_DIRECTION",Vector2.RIGHT)
	dmg=min(dmg,damage_cap)
	
	if victim==ball:
		if dir!=null and knockback!=-1.0:
			
			var velocity = ball.get_velocity()
			var new_dir: Vector2 = dir
			knockback*=knockback_scale
			##Use directional strength to determine knockback angle
			##Lerp between 0 to 1 to determine how much influence over the ball's
			##Direction we influence to our target direction
			
			var body_dir = velocity.normalized()
			new_dir = body_dir.lerp(dir,directional_strength).normalized()
			
			if knockback!=0.0:
				var new_knockback
				if knockback < 1.0:
					new_knockback = velocity.length()
				else:
					new_knockback = velocity.length() + knockback
				ball.set_velocity(new_dir * new_knockback)
			##VFX ON HIT
		if vfx_particle!=null:
			
			var particle = ParticleSpawner._spawn_particle_effect(load(vfx_particle),ball.global_position,vfx_particle_dir)
			#print(particle)
			#particle.reparent(ball)
			#particle.get_node("CPUParticles2D").amount=round(hitstop*10)
			
		ball.got_hit.emit()
		HitstopManager.set_histop(val_hitstop)
		var critted=false
		var reduced=false
		##Check if it crits
		if crit_chance!=null:
			##If it crits
			if randf()<crit_chance and (crit_immune==false):
				critted=true
				EventManager.critted.emit(ball)
				if attacker!=null:
					EventManager.critter.emit(attacker)
				if dmg!=0.0 and crit_multiplier!=null:
					dmg=dmg*crit_multiplier
					dmg=dmg_update(dmg)
					
				if dmg!=0.0 and !is_muted(mute_num):
					PopUpManager.damage_number(dmg, ball.global_position, "CRIT")
				HitstopManager.set_histop(critstop)
			else:
				##If it doesnt crit check if it does damage
				if dmg!=0.0:
					if damage_scale<1.0 and !type.has("STATUS_EFFECT"):
						var reduced_dmg=(dmg*damage_scale)
						
						negated_damage = dmg-reduced_dmg
						
						
						var rounded_dmg=round(reduced_dmg)
						var is_smaller_than_1 = reduced_dmg<1
						
						if (is_smaller_than_1 and reduced_dmg<dmg) or (!is_smaller_than_1 and rounded_dmg<dmg):
							reduced=true
							dmg=reduced_dmg
							dmg=dmg_update(dmg)
							if !is_muted(mute_num):
								PopUpManager.damage_number(dmg, ball.global_position,"REDUCED")
						else:
							if !is_muted(mute_num):
								PopUpManager.damage_number(dmg, ball.global_position)
					elif damage_scale>1.0 and !type.has("STATUS_EFFECT"):
						var multiplied_dmg=dmg*damage_scale
						dmg=multiplied_dmg
						dmg=dmg_update(dmg)
						if multiplied_dmg>dmg:
							
							if !is_muted(mute_num):
								PopUpManager.damage_number(multiplied_dmg, ball.global_position,"AMPLIFIED")
						else:
							if !is_muted(mute_num):
								PopUpManager.damage_number(dmg, ball.global_position)
					else:
						if !is_muted(mute_num):
							PopUpManager.damage_number(dmg, ball.global_position)
						
		dmg=dmg_update(dmg)
		if dmg>=1.0:
			dmg = int(dmg)
		
			
		var success_data={"ATTACKER":attacker,"VICTIM":victim,"TYPE":type,"CRIT":critted,"ID":id,"DAMAGE":dmg,"METER_SCALE":meter_scale,"MISC":misc,"NEGATED_DMG":negated_damage}
		
		
		EventManager._successfully_damaged_.emit(success_data)
		
		##PLAYING HIT NOISE
		if dmg!=0.0 or true:
			if !critted:
				var volume_mod=1.0
				var pitch_mod=1.0
				##If no sfx were sent, we dont play sound
				##Else we play the sound they sent
				if sfx!="":
					if reduced:
						volume_mod=0.65
						pitch_mod=0.7
				
					SoundQueue.play(sfx,pitch_mod+0.25*(randf()-0.5),volume_mod)
			damaged.emit(dmg,critted)
			
	##If we hit someone
	elif attacker==ball:
		if self_knockback!=null and dir!=null:
			if self_knockback>0.0:
				await get_tree().physics_frame
				ball.set_velocity(-dir* (ball.get_velocity().length()+self_knockback))




func is_muted(mute_num):
	return mute_num or mute_numbers

func dmg_update(dmg):
	dmg=min(dmg,damage_cap)
	dmg = round(dmg*10.0)/10.0
	return dmg
	
func _enter_tree():
	EventManager.hit.connect(hit_reg)
