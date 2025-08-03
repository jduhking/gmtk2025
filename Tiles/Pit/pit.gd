class_name Pit
extends Tile

enum PitState { EMPTY, WATER, FREEZE }
var current_state : PitState = PitState.EMPTY

func _ready() -> void:
	super()

func _on_season_changed(new_season : GameManager.SEASON):
	if GameManager.is_rain() or (current_state == PitState.FREEZE and !GameManager.is_freeze() and !GameManager.is_hot()):
		change_state(PitState.WATER)
	elif GameManager.is_hot():
		change_state(PitState.EMPTY)
	elif GameManager.is_freeze() and current_state == PitState.WATER:
		change_state(PitState.FREEZE)
		
func change_state(new_state : PitState):
	current_state = new_state
	match new_state:
		PitState.EMPTY:
			animator.play("empty")
		PitState.WATER:
			animator.play("water")
		PitState.FREEZE:
			animator.play("freeze")
			
func _process(delta: float) -> void:
	if current_state == PitState.EMPTY:
		var collisions = $Area2D.get_overlapping_bodies()
		for collision : CharacterBody2D in collisions:
			collision.collision_layer = 0
			if collision is Player:
				collision.died.emit(GameManager.get_grid_position(global_position))
			elif collision is Rock:
				collision.rock_fall()
				
				
