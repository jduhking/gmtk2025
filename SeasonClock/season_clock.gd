class_name SeasonClock
extends Node2D

var current_angle : float = 0

@onready var clock_hand = $ClockHand

@export var season_to_offset = { GameManager.SEASON.GROW : TAU * 0.875, GameManager.SEASON.HOT : PI*0.3, GameManager.SEASON.RAIN : PI*0.75, GameManager.SEASON.FREEZE : TAU * 0.62}

func _ready() -> void:
	reset_hand()
	GameManager.season_changed.connect(_on_season_changed)
	GameManager.season_updated.connect(_on_season_updated)
	GameManager.game_state_changed.connect(_on_game_state_changed)
	
func reset_hand():
	set_clock_angle(season_to_offset[0])

func set_clock_angle(angle : float):
	clock_hand.rotation = angle
	#print("angle: ", clock_hand.rotation)
	
func _process(delta: float) -> void:
	#test_rotation(delta)
	pass
	
func test_rotation(delta : float):
	current_angle = wrapf(current_angle + delta * 60, 0, TAU)
	set_clock_angle(current_angle)
	
func _on_season_changed(new_season : GameManager.SEASON): 
	set_clock_angle(season_to_offset[new_season])
	
func _on_season_updated(elapsed_time : float):
	set_clock_angle(lerp_angle(season_to_offset[GameManager.current_season], season_to_offset[(GameManager.current_season + 1) % GameManager.SEASON.size()], elapsed_time / GameManager.time_in_a_season))

func _on_game_state_changed(new_state : GameManager.GameState):
	if new_state == GameManager.GameState.WIN:
		reset_hand()
		
