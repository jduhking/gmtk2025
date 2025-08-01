class_name Player
extends CharacterBody2D

@export var move_speed : float = 50

@export var block : Block
@export var seeds : int = 99999


func _ready() -> void:
	pass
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
		block.move(GameManager.DIRECTION.RIGHT)
	elif event.is_action_pressed("plant"):
		plant_seed(global_position)
		
		
func plant_seed(pos : Vector2):
	pos = GameManager.get_grid_position(pos)
	print("planting at pos: ", pos)
	if (is_standing_on_soil(pos) and GameManager.is_grow()) or GameManager.debug_mode:
		GameManager.spawn(GameManager.game_objects.push_plant_block, pos)
	else:
		print("cannot plant here")

func is_standing_on_soil(pos : Vector2):
	return GameManager.check_tile_type(pos) == Tile.TILETYPE.SOIL
