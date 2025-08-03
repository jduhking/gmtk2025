class_name MainCamera
extends Camera2D

var min_x : float
var max_x : float
var min_y : float
var max_y : float
var real_max_y : float
var real_min_y : float
var real_max_x : float
var real_min_x : float
var screen_width : float
var screen_height : float
var follow : Node2D

var offset_x : float
var offset_y : float

var tween : Tween 
@export var pan_speed : float = 120
# Called when the node enters the scene tree for the first time.
func _ready():
	GameManager.cam = self
	
	set_follow(GameManager.player)
	screen_width = get_viewport_rect().size.x
	screen_height = get_viewport_rect().size.y
	var rest_position = Vector2(clampf(follow.global_position.x, real_min_x, real_max_x), clampf(follow.global_position.y, real_min_y, real_max_y))
	
func _physics_process(delta):
	update_state(delta)
		
func set_follow(follow_node : Node2D):
	follow = follow_node
	
func update_state(delta):

	var rest_position = Vector2(
		clampf(follow.global_position.x + offset_x, real_min_x, real_max_x),
		clampf(follow.global_position.y + offset_y, real_min_y, real_max_y)
		)
	global_position = rest_position 


func update_bounds(max_y : float, min_y : float, max_x: float, min_x: float):
	real_max_y = max_y - 0.5 * (screen_height * 1.0/zoom.y)
	real_min_y = min_y + 0.5 * (screen_height * 1.0/zoom.y)
	real_max_x = max_x - 0.5 * (screen_width * 1.0/zoom.x)
	real_min_x = min_x + 0.5 * (screen_width * 1.0/zoom.x)
	
func update_bounds_node(max_y : NodePath, min_y : NodePath, max_x : NodePath, min_x : NodePath):
	real_max_y = get_node(max_y).global_position.y - 0.5 * (screen_height * 1.0/zoom.y)
	real_min_y = get_node(min_y).global_position.y + 0.5 * (screen_height * 1.0/zoom.y)
	real_max_x = get_node(max_x).global_position.x - 0.5 * (screen_width * 1.0/zoom.x)
	real_min_x = get_node(min_x).global_position.x + 0.5 * (screen_width * 1.0/zoom.x)
	
func pan_to(node : Node2D):
	set_physics_process(false)
	var rest_position = Vector2(
		clampf(node.global_position.x + offset_x, real_min_x, real_max_x),
		clampf(node.global_position.y + offset_y, real_min_y, real_max_y)
		)
	await Utils.property_tween(self, tween, self, "global_position", rest_position, global_position.distance_to(node.global_position) / pan_speed).finished
	set_physics_process(true)
