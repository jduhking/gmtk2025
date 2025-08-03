class_name Utils

static func intersect_shape(actor : Node2D, position : Vector2, shape : Shape2D, collide_with_areas : bool, collide_with_bodies : bool, collision_mask : int, exclusions : Array = []):
	var query := PhysicsShapeQueryParameters2D.new()
	query.transform.origin = position
	#print("position: ", position)
	query.shape = shape
	query.collide_with_areas = collide_with_areas
	query.collide_with_bodies = collide_with_bodies
	query.collision_mask = collision_mask
	query.exclude = exclusions
	var state_space := actor.get_world_2d().direct_space_state
	var result  = state_space.intersect_shape(query)
	#print("result: ", result, " at position: ", position)
	# -- DEBUG AREA VISUALIZATION --
	#var debug_area := Area2D.new()
	#
	#var debug_collision := CollisionShape2D.new()
	#var copy := RectangleShape2D.new()
	#copy.size = shape.size
	#debug_collision.shape = copy
#
	#debug_area.add_child(debug_collision)
	#debug_area.monitoring = true
	#debug_area.collision_layer = 0
	#debug_area.collision_mask = 0
#
	#GameManager.game.add_child(debug_area)
	#debug_area.global_position = position
	return result


static func kill_tween(tween : Tween):
	if tween:
		tween.kill()
		
static func property_tween(calling_object : Node2D, tween : Tween, object : Node2D, property : NodePath, final_value : Variant, duration: float,  callback : Callable = func ():, trans : Tween.TransitionType = Tween.TransitionType.TRANS_LINEAR, ease : Tween.EaseType = Tween.EaseType.EASE_IN_OUT) -> Tween:
	kill_tween(tween)
	tween = calling_object.get_tree().create_tween().set_trans(trans).set_ease(ease)
	tween.tween_property(object, property, final_value, duration)
	tween.tween_callback(callback)
	return tween
	
	
static func snap_floor(value : float, step : float) -> float:
	return floor(value / step) * step
	
static func sort_by_z_index(a, b) -> bool:
	return a.collider.owner.z_index >= b.collider.owner.z_index

static func create_adhoc_timer(calling_object : Node, wait_time : float, callback : Callable = func ():, one_shot : bool = true) -> Timer:
	var timer : Timer = Timer.new()
	
	var cleanup = func ():
		callback.call()
		if one_shot:
			timer.queue_free()

	calling_object.add_child(timer)
	timer.one_shot = one_shot
	timer.wait_time = wait_time
	timer.timeout.connect(cleanup)
	timer.start()
	return timer
	
static func kill_timer(timer):
	if is_instance_valid(timer):
		timer.stop()
		timer.queue_free()
	
