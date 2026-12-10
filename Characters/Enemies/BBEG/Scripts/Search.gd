extends State #BBEG Search State

@export var SearchSpeed: float = 75.0

func _enter(_previous_state: State) -> void:
	owner.Speed = SearchSpeed
