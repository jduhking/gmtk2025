class_name WaterBlock
extends Block

@export var max_steps : int = 10
var directions = [GameManager.DIRECTION.UP, GameManager.DIRECTION.DOWN, GameManager.DIRECTION.LEFT, GameManager.DIRECTION.RIGHT]

var count : int = 0

var flow_tiles : Array

func _ready() -> void:
	GameManager.season_updated.connect(_on_season_updated)
	GameManager.season_changed.connect(_on_season_changed)

func _on_season_updated(elapsed_time : float):
	if GameManager.is_rain():
		if count < max_steps and elapsed_time >= count * (GameManager.time_in_a_season / max_steps):
			spawn_flow_tile() 

			
func spawn_flow_tile():
	count += 1
	for dir in directions:
		var target_location : Vector2 = GameManager.get_grid_position(global_position) + dir * count * GameManager.TILE_SIZE
		var result = GameManager.is_tile_occupied(target_location)
		if result:
			var block = result[0].collider.owner as Block
			if block and block.block_type == BlockType.ROCK:
				block.move(dir, 1)
		flow_tiles.append(GameManager.spawn(GameManager.game_objects.flow_block, target_location))
		
func _on_season_changed(new_season : GameManager.SEASON):
	if GameManager.is_hot():
		count = 0
		if flow_tiles.size() > 0:
			for tile : Block in flow_tiles:
				tile.queue_free()
			flow_tiles.clear()
