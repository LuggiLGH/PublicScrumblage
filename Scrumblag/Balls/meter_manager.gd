extends Node
class_name MeterManager
var max_meter=100
var meter=0

signal meter_change
signal meter_full
signal meter_empty

func gain_meter(val):
	set_meter(meter+val)

func set_meter(val):
	meter=max(min(val,max_meter),0)
	meter_change.emit(meter)
	
	if meter==max_meter:
		meter_full.emit()
	
	if meter==0.0:
		meter_empty.emit()

func clear_meter():
	set_meter(0.0)

func lose_meter(val):
	set_meter(meter-val)
	
