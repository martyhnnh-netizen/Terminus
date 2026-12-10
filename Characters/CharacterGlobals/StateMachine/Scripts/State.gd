extends Node
class_name State

var state_machine: StateMachine = null

func _enter(previous_state: State) -> void:
	pass

func _exit(next_state: State) -> void:
	pass

func _physics_update(delta:float) -> void:
	pass

func _handle_input(event:InputEvent) -> void:
	pass
