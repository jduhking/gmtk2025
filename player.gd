class_name Player
extends CharacterBody2D

@export var move_speed : float = 50

@export var block : Block
@export var seeds : int = 99999

enum SEED { PUSH, BOMB }
var current_seed : SEED = SEED.PUSH

func _ready() -> void:
	GameManager.player = self
	#print("current tile: ", snapped(global_position, GameManager.TILE_SIZE * Vector2.ONE))

func _physics_process(delta: float) -> void:

	var direction = Vector2(Input.get_axis("left", "right"), Input.get_axis("up", "down"))
	
	if Input.is_action_pressed("speed-up"):
		GameManager.speed_up()
	else:
		GameManager.reset_time_speed()
	
	if direction:
		velocity = direction.normalized() * move_speed
	else:
		velocity = Vector2.ZERO


	move_and_slide()
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("debug"):
		block.move(GameManager.DIRECTION.UP)
	elif event.is_action_pressed("plant"):
		plant_seed(global_position)
	elif event.is_action_pressed("toggle-seed"):
		toggle_seed()
		
		
func plant_seed(pos : Vector2):
	pos = GameManager.get_grid_position(pos)
	#print("planting at pos: ", pos)
	if (is_standing_on_soil(pos) and GameManager.is_grow()) or GameManager.debug_mode:
		if current_seed == SEED.PUSH:
			GameManager.spawn(GameManager.game_objects.push_plant_block, pos)
		else:
			GameManager.spawn(GameManager.game_objects.bomb_plant_block, pos)

	else:
		print("cannot plant here")

func is_standing_on_soil(pos : Vector2):
	return GameManager.check_tile_type(pos) == Tile.TILETYPE.SOIL

func toggle_seed():
	current_seed = (current_seed + 1) % SEED.size()
	print("current seed: ", SEED.keys()[current_seed])
