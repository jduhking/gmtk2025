class_name GateBlock
extends Block

func deactivate():
	animator.play("fall")
	await animator.animation_finished
	set_collision_layer_value(2, false)
