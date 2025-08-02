class_name Block
extends CharacterBody2D

@onready var current_tile : Vector2 = GameManager.get_grid_position(global_position)

enum BlockType { ROCK, BUTTON }
@export var block_type : BlockType = BlockType.ROCK

func _ready() -> void:
	global_position = current_tile
	
func move(direction : Vector2, num_tiles : int = 1) -> bool:
	var target_tile : Vector2 = current_tile + direction * num_tiles * GameManager.TILE_SIZE
	
	if !GameManager.is_tile_occupied(target_tile) and GameManager.is_tile_occupied(target_tile, 1):
		current_tile = GameManager.get_grid_position(target_tile)
		global_position = current_tile
		return true
	
	print("Could not move as tile %s is occupied" % target_tile)
	return false
