class_name Rock
extends Block

@export var move_speed : float = 120

enum RockState { STILL, MOVING }

var directions : Array = [GameManager.DIRECTION.UP, GameManager.DIRECTION.DOWN, GameManager.DIRECTION.LEFT, GameManager.DIRECTION.RIGHT]
var move_dir : Vector2
var current_state : RockState = RockState.STILL

var slide_elapsed_time : float = 0 
var total_slide_time : float = 0

var target_tile : Vector2

@export_flags_2d_physics var detection_mask : int

func _ready() -> void:
	super()
	
func change_state(new_state : RockState):
	current_state = new_state
	match new_state:
		RockState.STILL:
			velocity = Vector2.ZERO
			global_position = GameManager.get_grid_position(global_position)
		RockState.MOVING:
			slide_elapsed_time = 0
			total_slide_time = target_tile.distance_to(current_tile) / move_speed
			#print("calculating total slide time: ", total_slide_time, " given target tile: ", target_tile, " and move speed ", move_speed, " and current tile: ", current_tile)
			velocity = move_dir * move_speed
			
	
func update_state(delta : float):
	match current_state :
		RockState.STILL:
			pass
		RockState.MOVING:
			slide_elapsed_time += delta
			move_and_slide()
			if slide_elapsed_time >= total_slide_time or !GameManager.current_season == GameManager.SEASON.FREEZE:
				change_state(RockState.STILL)
				return
				
func push(dir : Vector2):
	var limit : int = 1000
	var count : int = 1
	
	while count < limit:
		var last_target_tile : Vector2 = target_tile
		target_tile = current_tile + dir * count * GameManager.TILE_SIZE
		if !GameManager.is_tile_occupied(target_tile,1):
			target_tile = last_target_tile
			break
		if !current_tile_is_ice(target_tile):
			break
		count += 1
	#print("target tile: ", target_tile)
	move_dir = dir
	change_state(RockState.MOVING)


func _physics_process(delta: float) -> void:
	current_tile = GameManager.get_grid_position(global_position)
	update_state(delta)
	
func current_tile_is_ice(current_tile : Vector2) -> bool:
	var result = GameManager.is_tile_occupied(current_tile, detection_mask)
	if result:
		result.sort_custom(Utils.sort_by_z_index)
		var tile = result[0].collider as WaterBlock
		if tile:
			if tile.current_state == WaterBlock.WaterState.FREEZE:
				return true
	
	result = GameManager.is_tile_occupied(current_tile, 1)
	if result:
		result.sort_custom(Utils.sort_by_z_index)
		var tile = result[0].collider.owner as Pit
		if tile and tile.current_state == Pit.PitState.FREEZE:
			return true
		
	return false
	
	
func move(direction : Vector2, num_tiles : int = 1) -> bool:
	var tile : Vector2 = current_tile + direction * num_tiles * GameManager.TILE_SIZE
	
	if GameManager.is_tile_occupied(tile, 1):
		var result = GameManager.is_tile_occupied(tile, detection_mask)
		if result:
			var water_block = (result[0].collider as WaterBlock)
			if !water_block:
				#print("Could not move as tile %s is occupied" % tile)
				return false
		current_tile = GameManager.get_grid_position(tile)
		global_position = current_tile
		return true
	
	#print("Could not move as tile %s is occupied" % target_tile)
	return false

func rock_fall():
	animator.play("fall")
	
func on_rock_fallen():
	queue_free()
