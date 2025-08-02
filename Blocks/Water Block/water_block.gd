class_name WaterBlock
extends Block

@onready var animator : AnimationPlayer = $AnimationPlayer

@export var max_steps : int = 10
var directions : Array = [GameManager.DIRECTION.UP, GameManager.DIRECTION.DOWN, GameManager.DIRECTION.LEFT, GameManager.DIRECTION.RIGHT]
var current_dirs : Array
enum WaterState { WATER, FREEZE }
var current_state : WaterState = WaterState.WATER

var count : int = 0
var flow_tiles : Array = []

func _ready() -> void:
	super()
	GameManager.season_updated.connect(_on_season_updated)
	GameManager.season_changed.connect(_on_season_changed)
	change_state(WaterState.WATER)

func _on_season_changed(new_season : GameManager.SEASON):
	if GameManager.is_hot():
		count = 0
		for tile : Node2D in flow_tiles:
			tile.queue_free()
		flow_tiles.clear()
			
	if GameManager.is_freeze():
		change_state(WaterState.FREEZE)
	elif current_state != WaterState.WATER:
		change_state(WaterState.WATER)
	
		

func change_state(new_state : WaterState):
	current_state = new_state
	match new_state:
		WaterState.WATER:
			animator.play("water")
			current_dirs = directions.duplicate(true)
		WaterState.FREEZE:
			animator.play("freeze")

func _on_season_updated(elapsed_time : float):
	if GameManager.is_rain():
		if count < max_steps and elapsed_time >= count * (GameManager.time_in_a_season / max_steps):
			spawn_flow_tile() 
			
func spawn_flow_tile():
	count += 1
	var dirs_to_remove = []
	for dir in current_dirs:
		var target_location : Vector2 = GameManager.get_grid_position(global_position) + dir * count * GameManager.TILE_SIZE
		if !GameManager.is_tile_occupied(target_location, 1):
			dirs_to_remove.append(dir)
			continue
		var result = GameManager.is_tile_occupied(target_location)
		if result:
			var block = result[0].collider.owner as Block
			if block and block.block_type == BlockType.ROCK:
				if !block.move(dir, 1):
					dirs_to_remove.append(dir)
					continue
		flow_tiles.append(GameManager.spawn(GameManager.game_objects.flow_block, target_location))
	
	if dirs_to_remove.size() > 0:
		for dir in dirs_to_remove:
			current_dirs.erase(dir)
