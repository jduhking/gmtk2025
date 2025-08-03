extends Node

@onready var time_label : Label = $Time
@onready var transition : ColorRect = $CanvasLayer/Transition

@export var fade_time : float = 0.8
var tween : Tween

@onready var health_bar : TextureProgressBar = $CanvasLayer/HealthBar
@onready var bag : Bag = $CanvasLayer/Bag

func _ready() -> void:
	GameManager.total_time_updated.connect(_on_time_updated)
	transition.color.a = 1
	health_bar.max_value = GameManager.MAX_YEARS
	
	
func _on_time_updated(time : float): 
	# Calculate hours, minutes, and seconds
	
	var secs = int(fmod(time, 60))
	var mins = int(fmod(time / 60, 60))
	var hours = int(time / 3600)

	var time_passed = ""

	if hours > 0:
		time_passed = "%02d:%02d:%02d" % [hours, mins, secs]
	elif mins > 0:
		time_passed = "%d:%02d" % [mins, secs]
	else:
		time_passed = "%d" % [secs]

	time_label.text = "Time: %s " % time_passed
	
func fade_to_black():
	await Utils.property_tween(self, tween, transition, "color:a", 1, fade_time).finished

func fade_from_black():
	await Utils.property_tween(self, tween, transition, "color:a", 0, fade_time).finished

		
func set_health_bar(value : float):
	#print('value: ', value)
	health_bar.value = value

	
