class_name Pit
extends Tile

enum PitState { EMPTY, WATER, FREEZE }
var current_state : PitState = PitState.EMPTY

@onready var collider : StaticBody2D = $StaticBody2D

func _ready() -> void:
	super()
	set_collider_active(true)

func _on_season_changed(new_season : GameManager.SEASON):
	if GameManager.is_rain() or (current_state == PitState.FREEZE and !GameManager.is_freeze() and !GameManager.is_hot()):
		change_state(PitState.WATER)
	elif GameManager.is_hot():
		change_state(PitState.EMPTY)
	elif GameManager.is_freeze() and current_state == PitState.WATER:
		set_collider_active(false)
		change_state(PitState.FREEZE)
		

func change_state(new_state : PitState):
	current_state = new_state
	match new_state:
		PitState.EMPTY:
			set_collider_active(true)
			animator.play("empty")
		PitState.WATER:
			animator.play("water")
		PitState.FREEZE:
			animator.play("freeze")
			
			
func set_collider_active(value : bool):
	collider.set_collision_layer_value(2, value)
	
