extends State #BBEG Chase State

@export var ChaseSpeed: float = 150.0

@onready var BBEGLineOfSight: LineOfSight = %BBEGLineOfSight
@onready var pathfinder: NavigationAgent2D = %Pathfinder


func _enter(_previous_state: State) -> void:
	print("Chasing")
	BBEGLineOfSight.ViewAngle = 180
	owner.Speed = ChaseSpeed


func _physics_update(_delta:float) -> void:
	owner.LastKnownPlayerPosition = get_tree().get_first_node_in_group("Player").global_position
	pathfinder.target_position = owner.LastKnownPlayerPosition
	if not BBEGLineOfSight._has_line_of_sight(): state_machine._change_state("Investigate")
