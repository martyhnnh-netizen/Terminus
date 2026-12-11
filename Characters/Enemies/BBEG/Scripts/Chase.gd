extends State #BBEG Chase State

@export var ChaseSpeed: float = 150.0

@onready var BBEGLineOfSight: LineOfSight = %BBEGLineOfSight


func _enter(_previous_state: State) -> void:
	owner.Speed = ChaseSpeed


func _physics_update(_delta:float) -> void:
	if not BBEGLineOfSight._has_line_of_sight(): state_machine._change_state("Search")
