extends Node
class_name State

var state_machine: Node = null

func enter(previous_state: State) -> void:
	pass

func exit(next_state: State) -> void:
	pass

func physics_update(delta:float) -> void:
	pass

func handle_input(event:InputEvent) -> void:
	pass
