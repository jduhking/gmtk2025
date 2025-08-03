class_name ButtonBlock 
extends Block

@export var gates_group : Node2D 
var activated : bool = false

func _on_body_enter(body : Node2D):
	if body is Rock and !activated:
		if animator:
			animator.play("pressed")
		for gate : GateBlock in gates_group.get_children():
			gate.deactivate()
