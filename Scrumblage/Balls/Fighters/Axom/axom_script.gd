extends BehaviourScript
@onready var meter_manager = $"../MeterManager"
@onready var rotater = $"../Rotater"

var bite_time:float=0.0
var i_frame:float=0.0
var i_frame_length:float=0.2

func _ready():
	super()
	update_bs()
@onready var bite_label: Label = $"../StatsUI/BallStatDisplay/Box/BattleBar/BiteStrength"

func update_bs():
	if bite_label:
		bite_label.text=str(round(bite_strength*10)/10.0)
	sc.set_base_stat("SplashDamager.damage",floor(bite_strength))


func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var type = data["TYPE"]

	if attacker==ball:
		if type.has( "CONTACT"):
			$"../Visuals/Default".set_visual("Bite")
			bite_time=0.3
			SoundQueue.play("res://Sounds/teeth-chomp-fx.wav",1,0.3)
			Global.quake_trigger.emit(0.2)
			bite_strength+=1.5*victim.get_value_scale()
			update_bs()


var bite_strength = 8

var swimming=false
var meter_gain_rate=7
var meter_lose_rate=22.5
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	
	
	if !swimming:
		if i_frame>0.0:
			i_frame-=delta
			if i_frame<=0:
				sc.set_base_stat("HitProcessor.immune",false)
		meter_manager.gain_meter(meter_gain_rate*delta)
		if meter_manager.is_full():
			swim(true)
			
			
	else:
		meter_manager.lose_meter(meter_lose_rate*delta)
		var swim_speed = lerp(100.0, 1050.0, meter_manager.scale_value())
		sc.set_base_stat("Ball.velocity", swim_speed)
		
		if meter_manager.is_empty():
			swim(false)
			i_frame=i_frame_length
			sc.set_base_stat("HitProcessor.immune",true)

	if bite_time>0:
		bite_time=max(0,bite_time-delta)
		if bite_time==0:
			$"../Visuals/Default".set_visual("Default")
	
	if swimming:
		
		var interval = interval_calc()
		timer -= delta
		
		if timer <= 0.0:
			timer = interval
			
			#Toggle pitch back and forward
			use_a = !use_a
			
			if use_a:
				SoundQueue.play("res://Sounds/pixel-bass-bit-jaw_G.wav",dive_pitch,dive_volume)
			else:
				SoundQueue.play("res://Sounds/pixel-bass-bit-jaw_G.wav",dive_pitch+0.05,dive_volume)
				
func interval_calc():
	return lerp(0.1, 1.1,  pow(clamp(meter_manager.meter / 100.0, 0.0, 1.0),1.25))

var dive_pitch=1.0
var dive_volume=1.0
var timer=0.0
var use_a := true
	


func swim(truefalse:bool):
	if truefalse:
		ball.add_to_group("Invisible")
		swimming=true
		#sc.set_base_stat("Mood.disabled",true)
		sc.set_base_stat("Ball.velocity",1050)
		sc.set_base_stat("HitProcessor.immune",true)
		ball.set_collision_layer_value(5,false)
		ball.set_collision_layer_value(6,false)
		ball.set_collision_layer_value(7,false)
		ball.set_collision_mask_value(5,false)
		$"../Visuals".visible=false
		$"../Visuals2".visible=true
		rotater.visible=false
		sc.set_base_stat("Hitbox.collision_disabled",true)
		SoundQueue.play("res://Sounds/water-splashing-sound-effect.wav",1,0.8)
		use_a = true
		
	
	else:
		
		ball.remove_from_group("Invisible")
		swimming=false
		#sc.set_base_stat("Mood.disabled",false)
		sc.set_base_stat("Ball.velocity",400)
		sc.set_base_stat("HitProcessor.immune",false)
		ball.set_collision_layer_value(5,true)
		ball.set_collision_layer_value(6,true)
		ball.set_collision_layer_value(7,true)
		ball.set_collision_mask_value(5,true)
		$"../Visuals".visible=true
		$"../Visuals2".visible=false
		rotater.visible=true
		sc.set_base_stat("Hitbox.collision_disabled",false)
		$"../SplashHitbox".detect_tick()
		HitstopManager.set_histop(hitstop_emerge)
		teeth_move.modulate.a=1
		var tween=create_tween()
		tween.tween_property(teeth_move,"modulate:a",0.0,0.5)
		SoundQueue.play("res://Sounds/water-splashing-sound-effect.wav",0.6,1.3)
	
@onready var teeth_move = $"../SplashHitbox/TeethMove"

var hitstop_emerge = 0.4
