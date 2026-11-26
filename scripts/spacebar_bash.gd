extends Control

#Emitted every time the bar reaches max_fill (like an Unreal Event Dispatcher)
signal bar_filled(new_count: int)

#@export exposes variables in the Inspector, but we will set some base values.
@export var fill_per_bash: float = 14.0
@export var decay_per_second: float = 18.0
@export var max_fill: float = 100.0

@onready var bash_bar: ProgressBar = $CenterContainer/VBoxContainer/BashBar
@onready var counter_label: Label = $CenterContainer/VBoxContainer/CounterLabel

var current_fill: float = 0.0
var bash_count: int = 0

func _ready() -> void:
	bash_bar.min_value = 0.0
	bash_bar.max_value = max_fill
	update_ui() #updates UI upon ready, meaning the bar starts at 0, or current_fill in this case
	

func _process(delta: float) -> void:
	#acheck for Spacebar input mapped to "bash" in Project Settings -> Input Map, u could rename this w/e..
	if Input.is_action_just_pressed("bash"):
		on_bash_pressed()
		
	#if Input.is_action_pressed("bash"): #Unhide this to check out the different in input actions
		#on_bash_pressed()

	#apply continuous decay over delta time (equivalent to Unreal Event Tick)
	if current_fill > 0.0 and decay_per_second > 0.0:
		current_fill = max(0.0, current_fill - decay_per_second * delta) 
		#max returns the maximum of the given numeric values. This basically means we wont go below 0, even if it returns -2 
		update_ui()

	
func on_bash_pressed() -> void:
	current_fill += fill_per_bash

	#Did the bar reach 100%? Increment counter and reset bar
	if current_fill >= max_fill:
		bash_count += 1
		current_fill = current_fill - max_fill #Designed to keep progress if we overfill the bar, not necassary but kinda cool!
		bar_filled.emit(bash_count)

	update_ui()

func update_ui() -> void:
	bash_bar.value = current_fill
	counter_label.text = "Bashes Completed: %d" % bash_count
