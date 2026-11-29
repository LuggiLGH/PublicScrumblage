extends BehaviourScript
@onready var health_manager: HealthManager = $"../HealthManager"
@onready var meter_manager = $"../MeterManager"
@onready var rotater = $"../Rotater"
var active:bool=false
var spawn_pool = {
	#"Thong":preload("res://Balls/Fighters/Tsumi/CloneThong/clone_thong.tscn"),
	#"Hyla":preload("res://Balls/Fighters/Tsumi/CloneHyla/clone_hyla.tscn"),
	#"Aonani":preload("res://Balls/Fighters/Tsumi/CloneAonani/clone_aonani.tscn"),
	#"Vee":preload("res://Balls/Fighters/Tsumi/CloneVee/clone_vee.tscn"),
	#"Tablet":preload("res://Balls/Fighters/Tsumi/ball_tablet.tscn"),
	#"Mandalyn":preload("res://Balls/Fighters/Tsumi/CloneMandalyn/clone_mandalyn.tscn"),
	#"Hiro":preload("res://Balls/Fighters/Tsumi/CloneHiro/clone_hiro.tscn"),
	#"Beta":preload("res://Balls/Fighters/Tsumi/CloneBeta/clone_beta.tscn"),
	#"Axom":preload("res://Balls/Fighters/Tsumi/CloneAxom/clone_axom.tscn"),
	#"Hones":preload("res://Balls/Fighters/Tsumi/CloneHones/clone_hones.tscn"),
	#"Kordell":preload("res://Balls/Fighters/Tsumi/CloneKordell/clone_kordell.tscn"),
	#"Mgg":preload("res://Balls/Fighters/Tsumi/CloneMGG/clone_mgg.tscn"),
	#"Paprika":preload("res://Balls/Fighters/Tsumi/ClonePaprika/clone_paprika.tscn"),
	#"Pootis":preload("res://Balls/Fighters/Tsumi/ClonePootis/clone_pootis.tscn"),
	#"Hanate":preload("res://Balls/Fighters/Tsumi/CloneHanate/clone_hanate.tscn"),
	#"Xeb":preload("res://Balls/Fighters/Tsumi/CloneXeb/clone_xeb.tscn"),
	#"Orwyn":preload("res://Balls/Fighters/Tsumi/CloneOrwyn/clone_orwyn.tscn"),
	"Phil":preload("res://Balls/Fighters/Phil/ball_phil.tscn"),
	
	
	#"Sword":preload("res://Balls/Fighters/Tsumi/CloneSword/clone_sword.tscn"),
}
##("res://Balls/Fighters/Tsumi/ball_mandalyn_clone.tscn"):{"SIZE":3,"CHANCE":20,"RES":preload("res://Balls/Fighters/Tsumi/ball_mandalyn_clone.tscn")},

var summon_cd=8
var timer=0.0
var count:float=1
var base_count:float=1
var health_start=10
@onready var count_label = $"../StatsUI/BallStatDisplay/Box/BattleBar/Count"
var my_stuff = {}
var stuff_time = {}

@onready var weapon: Sprite2D = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon"
@onready var weapon_spawn: Sprite2D = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/WeaponSpawn"

@onready var auto_gain: Node = $AutoGain
@onready var animation_player: AnimationPlayer = $"../Cutscene/AnimationPlayer"

const SIDEWALK_MAP = preload("uid://b2x8nf3amjf1x")
		
func _ready():
	super()
	ball.knocked_down.connect(down_clear)
	ball.tree_exiting.connect(clear_summons)
	set_count(12.5)
	count_label.text=str(health_start)
	set_hstart(10)
	
	health_manager.health_changed.connect(scream)
	
	var closest_opponent = Global.closest_ball(ball)
	
	if Global.skin_mode == "Filler" && Global.game_mode == Global.GAME_MODES.ONEVONE:
		var parent = ball.get_parent()
		var arena = parent.get_node("Arena/StageBackground")
		arena.texture = SIDEWALK_MAP
	else:
		$"../Cutscene".visible = false
	
	await get_tree().process_frame
	
	match ball.skin:
		"Halloween":
			$"../Visuals/Default/Default".offset.y = -85
			$"../Visuals/Hurt/Hurt".offset.y = -85
			$"../StatsUI/BallStatDisplay/Box/BattleBar/Icon".position = Vector2(-17.0, -21.0)
			$"../StatsUI/BallStatDisplay/Box/BattleBar/Icon".scale = Vector2(1.08, 1.08)
	
	await EventManager.round_start
	if ball.skin == "Filler" && closest_opponent.name == "PaprikaBall":
		MusicManager.pause_music()
		HitstopManager.timer = -1.0
		HitstopManager.hitstopped = true
		HitstopManager.set_stop.emit(true)
		
		animation_player.play('ActualCutscene')
		await animation_player.animation_finished
		HitstopManager.timer = 0.0
		HitstopManager.hitstopped = false
		HitstopManager.set_stop.emit(false)
		MusicManager.play_music(load("res://Balls/Fighters/Tsumi/FillerWeek/song that plays when getting jumped by paprikas i guess.mp3"), 0.0, true)

var scream_played : bool = false
func scream(health):
	if health <= 2 && !scream_played && ball.skin == "Filler":
		SoundQueue.play("res://Balls/Fighters/Tsumi/FillerWeek/SFX/scream.ogg", 1.0, 1.0)
		scream_played = true

func set_hstart(val):
	health_start=val
	count_label.text=str(int(floor(health_start)))
	
func set_count(val):
	count=val
	auto_gain.gain_rate = count
	
func _physics_process(delta):
	if !Global.can_act(ball) or ball.freezed:
		return
	#if active:
		#meter_manager.lose_meter(10*delta) 
		#if meter_manager.meter ==0:
			#clear_summons()
			#base_count+=1
			#set_count(base_count)
	#else:
		#
		#set_count(count+25/100.0*delta)
	
	if meter_manager.is_full():
		summon_stuff()
	

	#timer+=delta
	#if timer>summon_cd:
		#summon_stuff()
		#timer=0.0

func down_clear():
	if Global.game_mode!=Global.GAME_MODES.RAID:return
	clear_summons()
func clear_summons():
	for i in my_stuff.keys():
		if my_stuff.get(i,null)!=null:
			my_stuff[i].queue_free()
			my_stuff[i]=null
	#active=false
	
var spawn_value:float=0.0



func summon_stuff():
	sc.set_base_stat("Ball.velocity",75)
	sc.set_base_stat("Rotater.locked",true)
	meter_manager.clear_meter()
	weapon.visible=false
	weapon_spawn.visible=true
	match ball.skin:
		"Halloween":
			SoundQueue.play("res://Balls/Fighters/Tsumi/scribblenaut sound.mp3",1,1.5)
		_: #for context the underscore is the value by default if match doesnt find anything,,, pretty handy yippee!!!!
			SoundQueue.play("res://Sounds/pencil-writing-fx_B_minor.wav",1,1.5)
		
	await delay(1.2)
	sc.set_base_stat("Ball.velocity",600)
	sc.set_base_stat("Rotater.locked",false)
	weapon.visible=true
	weapon_spawn.visible=false
	
	if my_stuff.size()>=3:
		var oldest =""
		for i in stuff_time.keys():
			if oldest=="":
				oldest = i
			elif stuff_time[oldest]>stuff_time[i]:
				oldest=i
			
	
	summon_thing()
	
	#set_count(count+1)
		#if !Global.can_act(ball):
			
#
#func get_resource_rand():
	#var spawn_pool_copy=spawn_pool.duplicate(true)
	#for i in spawn_pool.keys():
		#if spawn_pool[i]["SIZE"]>spawn_value:
			#spawn_pool_copy.erase(i)
	#
	#for thing in my_stuff.keys():
		###If we have spawned something with the single flag
		#if spawn_pool[thing].get("SINGLE",false) and my_stuff[thing].size()>0:
			#for i in spawn_pool.keys():
				###Look for thing with that resource path
				#if thing==i:
					#spawn_pool_copy.erase(i)
					#break
	#
	#var total_chance:float=0.0
	#for i in spawn_pool_copy.values():
		#total_chance+=i["CHANCE"]
		#
	#var index = randf()*total_chance
	#for i in spawn_pool_copy.keys():
		#if index <=spawn_pool_copy[i]["CHANCE"]:
			#spawn_value-=spawn_pool_copy[i]["SIZE"]
			#return spawn_pool_copy[i]["RES"]
		#else:
			#index-=spawn_pool_copy[i]["CHANCE"]
func get_resource():
	var res
	var keys = spawn_pool.keys()
	##Commented out for repeats
	for i in my_stuff.keys():
		if my_stuff.get(i,null)!=null:
			keys.erase(i)
			
	if keys.size()==0:
		return "NULL"
		
	return keys.pick_random()
	


func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var id = data["ID"]
	if victim.is_in_group("AntiInteract"):
		return
	if attacker == ball:
		
		set_hstart(health_start+1*victim.get_value_scale())
	
	
func summon_thing():
	var key = get_resource()
	if key=="NULL":
		return
	var clone:BallBodyBase = spawn_thing(spawn_pool[key],false)
	clone.skin="Default"
	clone.global_position=$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual".global_position
	clone.get_node("HealthManager").max_health = floor(health_start)
	
	clone.groups.clear()
	clone.groups.append("Clone")
	clone.groups.append("Minion")
	clone.skin = "Sketch"
	
	clone.set_meta("HITSTOP_SCALE_GLOBAL",0)
		
		
	var stats = clone.get_node("StatsUI")
	if stats:
		stats.queue_free()
		
	set_hstart(health_start+5)
	
	var dir =Vector2.RIGHT.rotated(rotater.rotation)
	clone.global_position+=dir*55
	
	my_stuff[key]=(clone)
	stuff_time[key]=Time.get_ticks_msec()
	ball.get_parent().call_deferred("add_child",clone)
	
	clone.set_team(ball.team)
	clone.tree_exiting.connect(remove_stuff.bind(clone))
	clone.hitstop_effect(ball.freezed)
	await clone.ready
	
	clone.set_team(ball.team)
	clone.set_velocity(dir*clone.velocity)
	
	if key=="Tablet":
		clone.get_node("TabletScript").tsumi=self
	
	
func remove_stuff(thing):
	my_stuff.erase(thing)
	stuff_time.erase(thing)
	
