## Gain meter when ball deals damage

extends Node
@onready var behaviour_script:BehaviourScript=get_parent()

## Enabled makes it gain, disable to stop
@export var enabled:bool=true

## Make sure the damage id matches this id to gain meter off of it.
## By default damage id should be blank
@export var id :String=""

## Multiplier to scale meter off the damage
## 3 Damage x 2 multiplier, 6 meter
@export var multiplier:float =1.0
@export var meter_manager:MeterManager

## Gained emitted every time you gain meter using it
signal gained

func _ready():
	EventManager._successfully_damaged_.connect(hit_process)

func hit_process(data):
	if !enabled:
		return
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var _id = data["ID"]
	var meter_scale = data["METER_SCALE"]
	if attacker==behaviour_script.ball or behaviour_script.spawn_list.has(attacker):
		if _id!=id:
			return
		if victim.is_in_group("AntiInteract"):
			return
		if !victim.is_in_group("Main"):
			meter_manager.gain_meter(dmg*multiplier*Global.ALT_SCALE*meter_scale)
		else:
			meter_manager.gain_meter(dmg*multiplier*meter_scale)
		gained.emit(meter_manager.meter)
