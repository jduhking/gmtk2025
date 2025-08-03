class_name Player
extends CharacterBody2D

@export var move_speed : float = 50

enum SEED { UP, RIGHT, DOWN, LEFT, BOMB }
var current_seed : SEED = SEED.UP

var push_time : float = 0.2
var push_elapsed_time : float = 0

var facing_direction : int = 1
var dead : bool = false 

@onready var animator : AnimationPlayer = $AnimationPlayer
signal died
signal seed_changed(new_seed : SEED)

func _ready() -> void:
	GameManager.player = self
	died.connect(_on_death)
	set_physics_process(false)
	GameManager.game_state_changed.connect(_on_game_state_changed)
	seed_changed.connect(UIManager.bag._on_seed_changed)
	
func _on_game_state_changed(new_state : GameManager.GameState):
	if !dead:
		if new_state == GameManager.GameState.GAME:
			set_physics_process(true)
		else:
			animator.play("idle")
			set_physics_process(false)
	#print("current tile: ", snapped(global_position, GameManager.TILE_SIZE * Vector2.ONE))

func _physics_process(delta: float) -> void:

	var direction = Vector2(Input.get_axis("left", "right"), Input.get_axis("up", "down"))
	
	if abs(direction.x) and facing_direction != direction.x:
		facing_direction = direction.x
		$Sprite2D.flip_h = facing_direction != 1
	
	if Input.is_action_pressed("speed-up"):
		animator.play("time")
		GameManager.speed_up()
	else:
		GameManager.reset_time_speed()
	
		if direction:
			velocity = direction.normalized() * move_speed
			animator.play("move")
		else:
			animator.play("idle")
			velocity = Vector2.ZERO
				
		move_and_slide()
		
		push_rock(delta)
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("plant"):
		plant_seed(global_position)
	elif event.is_action_pressed("toggle-seed"):
		toggle_seed()
	elif event.is_action_pressed("restart"):
		GameManager.restart_level()
		
func push_rock(delta : float):
	var last_slide_collision = get_last_slide_collision()
	if last_slide_collision:
		var slide_normal = -last_slide_collision.get_normal()
		var push_dir = Vector2(
			clamp(round(slide_normal.x), -1, 1),
			clamp(round(slide_normal.y), -1, 1)
		)
		if abs(push_dir.x) + abs(push_dir.y) == 1:
			var result = GameManager.is_tile_occupied(GameManager.get_grid_position(global_position) + push_dir, 2, [get_rid()])
			if result:
				var rock = result[0].collider as Rock
				if rock and rock.current_tile_is_ice(rock.current_tile) and rock.current_state == Rock.RockState.STILL:
						rock.push(push_dir)
				
func plant_seed(pos : Vector2):
	pos = GameManager.get_grid_position(pos)
	print("seed: %s " % SEED.keys()[current_seed])
	if (is_standing_on_soil(pos) and GameManager.is_grow()) or GameManager.debug_mode:
		if current_seed == SEED.UP:
			GameManager.spawn(GameManager.game_objects.push_plant_up, pos)
		elif current_seed == SEED.RIGHT:
			GameManager.spawn(GameManager.game_objects.push_plant_right, pos)
		elif current_seed == SEED.DOWN:
			GameManager.spawn(GameManager.game_objects.push_plant_down, pos)
		elif current_seed == SEED.LEFT:
			GameManager.spawn(GameManager.game_objects.push_plant_left, pos)
		else:
			GameManager.spawn(GameManager.game_objects.bomb_plant_block, pos)
			
		animator.play("plant")
		pause()
	

	else:
		print("cannot plant here")

func is_standing_on_soil(pos : Vector2):
	return GameManager.check_tile_type(pos) == Tile.TILETYPE.SOIL

func toggle_seed():
	current_seed = (current_seed + 1) % SEED.size()
	seed_changed.emit(current_seed)

	
func _on_death(tile : Vector2):
	global_position = tile + Vector2.ONE * GameManager.TILE_SIZE * 0.5
	set_physics_process(false)
	animator.play("fall")
	dead = true
	
func die_of_old_age():
	dead = true
	animator.play("death")
	set_physics_process(false)
	await animator.animation_finished
	GameManager.change_state(GameManager.GameState.GAMEOVER)
	

func end_of_fall():
	visible = false
	GameManager.change_state(GameManager.GameState.GAMEOVER)
	
func pause():
	animator.animation_finished.connect(unpause)
	set_physics_process(false)
	
func unpause(qnim_name : String):
	animator.animation_finished.disconnect(unpause)
	set_physics_process(true)
	
