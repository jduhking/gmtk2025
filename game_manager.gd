extends Node

const MAX_YEARS : int = 5

const NUM_SEASONS : int = 4
enum SEASON { GROW, HOT, RAIN, FREEZE }
enum GameState { NONE, GAME, GAMEOVER, WIN }


@export var current_level : int = 0
const MAX_LEVELS : int = 7

var bounds : Array[Area]

var game : Game
var player : Player
var cam : MainCamera

@export var game_objects : GameObjects

@export var debug_mode : bool = false


var current_state : GameState = GameState.NONE:
	set(value):
		current_state = value
		game_state_changed.emit(value)



@export_category("Time and Seasons")
 
@export var total_time_in_year : float = 30

@export var fast_forward_scale : float = 6
@export var time_scale : float = 1
var is_fast_forward : bool = false

@export var current_season : SEASON = SEASON.GROW
var time_in_a_season : float
var season_elapsed_time : float = 0
var total_elapsed_time : float = 0:
	set(value):
		total_elapsed_time = value
		total_time_updated.emit(value)
var num_of_years_passed : int = 0

@export_category("")

@export var game_over_time : float = 1

const TILE_SIZE : int = 32
const DIRECTION = { UP = Vector2(0,-1), DOWN = Vector2(0, 1), LEFT = Vector2(-1, 0), RIGHT = Vector2(1, 0), UPRIGHT = Vector2(1,-1), UPLEFT = Vector2(-1,-1), BOTTOMRIGHT = Vector2(1, 1), BOTTOMLEFT = Vector2(-1,1) }

signal season_changed(new_season : SEASON)
signal season_updated(elapsed_time : float)
signal game_state_changed(new_state : GameState)
signal total_time_updated(new_time : float)

func _ready():
	time_in_a_season = total_time_in_year / NUM_SEASONS
	season_updated.connect(_on_season_update)
	
func change_state(new_state : GameState):
	current_state = new_state
	match new_state:
		GameState.GAME:
			UIManager.set_health_bar(MAX_YEARS)
		GameState.GAMEOVER:
			print("Game Over!")
			await Utils.create_adhoc_timer(self, game_over_time).timeout
			await UIManager.fade_to_black()
			restart_level()
		GameState.WIN:
			UIManager.set_health_bar(MAX_YEARS)
			print("Level %d complete " % (current_level + 1))
			current_level = min(current_level + 1, MAX_LEVELS)
			go_to_level(current_level)
			
func change_season(new_season : SEASON):
	current_season = new_season
	season_changed.emit(new_season)
	match new_season:
		SEASON.RAIN:
			pass
		SEASON.FREEZE:
			pass
		SEASON.GROW:
			pass
		SEASON.HOT:
			pass
			
func update_season():
	season_updated.emit(season_elapsed_time)
			
func update_state(delta : float):
	match current_state:
		GameState.GAME:
			pass_time(delta)
			update_season()
		GameState.GAMEOVER:
			pass
		GameState.WIN:
			pass
			
func _physics_process(delta: float) -> void:
	update_state(delta)
	
func pass_time(delta : float):
	season_elapsed_time += time_increase(delta)
	total_elapsed_time += time_increase(delta)
	UIManager.set_health_bar(lerpf(0, MAX_YEARS, 1.0 - (total_elapsed_time / (total_time_in_year * MAX_YEARS))))
	if season_elapsed_time >= time_in_a_season:
		season_elapsed_time = 0
		change_season((current_season + 1) % SEASON.size())
	num_of_years_passed = floori(total_elapsed_time / total_time_in_year)
	if num_of_years_passed >= MAX_YEARS and !GameManager.player.dead:
		GameManager.player.die_of_old_age()
		
func _on_season_update(elapsed_time : float):
	pass
#	print("time elapsed since season started: ", elapsed_time, " total amount of time passed ", total_elapsed_time," number of years passed: ", num_of_years_passed)
#	print("current season: ", current_season)

func speed_up():
	is_fast_forward = true

func reset_time_speed():
	is_fast_forward = false
	
func time_increase(delta):
	return delta * ( fast_forward_scale if is_fast_forward else 1) * time_scale
	
func get_grid_position(pos : Vector2) -> Vector2:
	return Vector2(Utils.snap_floor(pos.x, TILE_SIZE), Utils.snap_floor(pos.y, TILE_SIZE))

func is_tile_occupied(tile : Vector2, collision_mask : int = 2, exclusions : Array = []):
	var collision_shape = RectangleShape2D.new()
	collision_shape.size = Vector2.ONE * GameManager.TILE_SIZE
	return Utils.intersect_shape(game, tile + Vector2.ONE * GameManager.TILE_SIZE * 0.5, collision_shape, true, true, collision_mask, exclusions)

func check_tile_type(current_tile : Vector2) -> Tile.TILETYPE:
	var result = is_tile_occupied(current_tile, 1)
	if result:
		result.sort_custom(Utils.sort_by_z_index)
		
		var tile = result[0].collider.owner as Tile
		if tile:
			return tile.tile_type
	
	print("no tile exists here")
	return Tile.TILETYPE.INVALID

	
func spawn(object : PackedScene, pos : Vector2):
	pos = get_grid_position(pos)
	#print("spawn pos: ", pos)
	var obj = object.instantiate()
	game.add_child(obj)
	obj.global_position = pos
	return obj
	
func is_grow() -> bool:
	return current_season == SEASON.GROW
	
func is_hot() -> bool:
	return current_season == SEASON.HOT

func is_freeze() -> bool:
	return current_season == SEASON.FREEZE
	
func is_rain() -> bool:
	return current_season == SEASON.RAIN
#
#func _input(event: InputEvent) -> void:
	#if event.is_action_pressed("debug"):
		#change_season((current_season + 1) % SEASON.size()
		#)
		
func go_to_level(level : int):
	await UIManager.fade_to_black()
	print("going to level: ", level)
	var area : Area = GameManager.bounds[level]
	print("area selected: ", area)
	GameManager.cam.update_bounds(area.max_y, area.min_y, area.max_x, area.min_x)
	GameManager.player.global_position = area.spawn_point
	GameManager.cam.global_position = area.spawn_point
	total_elapsed_time = 0
	cam.position_smoothing_enabled = false
	await UIManager.fade_from_black()
	change_season(SEASON.GROW)
	cam.position_smoothing_enabled = true
	await pan_to_clock()
	change_state(GameState.GAME)	
	
func _really_restart_level():

	var scene_tree = get_tree().current_scene
	if scene_tree != null:
		scene_tree.free()
	
	var game_scene = load("res://game.tscn").instantiate()
	get_tree().root.add_child(game_scene)
	get_tree().current_scene = game_scene
	
func restart_level():
	call_deferred("_really_restart_level")
	
func pan_to_clock():
	var clock : Clock = game.levels[current_level].clock
	await GameManager.cam.pan_to(clock)
	await GameManager.cam.pan_to(GameManager.player)
	

	
