extends State #BBEG Chase State

@export var ChaseSpeed: float = 150.0

func _enter(_previous_state: State) -> void:
	owner.Speed = ChaseSpeed
