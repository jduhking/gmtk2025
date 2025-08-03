class_name PushPlant
extends Block

enum PlantPart { SEED, BASE, TOP, STEM }

@export var current_part : PlantPart = PlantPart.SEED
@export var direction : Vector2 = GameManager.DIRECTION.UP

var seasons_passed : int = 1
const MAX_SEASONS : int = 3

var segments : Array = []

var direction_to_type := {
	GameManager.DIRECTION.UP: GameManager.game_objects.push_plant_up,
	GameManager.DIRECTION.RIGHT: GameManager.game_objects.push_plant_right,
	GameManager.DIRECTION.DOWN: GameManager.game_objects.push_plant_down,
	GameManager.DIRECTION.LEFT: GameManager.game_objects.push_plant_left,
}

func _ready() -> void:
	GameManager.season_changed.connect(_on_season_changed)
	
func _on_season_changed(new_season : GameManager.SEASON):
	if current_part == PlantPart.SEED or current_part == PlantPart.BASE:
		if seasons_passed >= MAX_SEASONS:
			current_part = PlantPart.BASE
			animator.play("base")
			clear_segments()
			queue_free()
		else:
			sprout()
			seasons_passed += 1

func sprout():
	var current_position = GameManager.get_grid_position(global_position)
	clear_segments()
	match seasons_passed:
		1:
			var top_point : Vector2 = current_position + direction * GameManager.TILE_SIZE
			var spawn : PushPlant = GameManager.spawn(direction_to_type[direction], top_point) 
			spawn.current_part = PlantPart.TOP
			spawn.animator.play("top")
			segments.append(spawn)
			move_obstacles(top_point)
				
		2:
			var top_point : Vector2 = current_position + direction * GameManager.TILE_SIZE * 2
			var spawn_1 : PushPlant = GameManager.spawn(direction_to_type[direction], current_position + direction * GameManager.TILE_SIZE) 
			spawn_1.current_part = PlantPart.STEM
			spawn_1.animator.play("stem")
			var spawn_2 : PushPlant = GameManager.spawn(direction_to_type[direction], top_point) 
			spawn_2.current_part = PlantPart.TOP
			spawn_2.animator.play("top")
			
			segments.append(spawn_1)
			segments.append(spawn_2)
			move_obstacles(top_point)
			
#func _process(delta: float) -> void:
	#print("animation: ", PlantPart.keys()[current_part].to_lower())
	#animator.play(PlantPart.keys()[current_part].to_lower())
	
			
func clear_segments():
	if segments.size() > 0:
		for segment in segments:
			segment.queue_free()
		segments.clear()
		
func move_obstacles(point : Vector2):
	var obstacle = GameManager.is_tile_occupied(point)
	if obstacle:
		var block = (obstacle[0].collider as Block)
		if block:
			block.move(direction, 1)
