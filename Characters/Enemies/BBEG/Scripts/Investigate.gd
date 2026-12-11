extends State #BBEG Investigate State (may cut)

@export var InvestigateSpeed: float = 100.0

@onready var BBEGLineOfSight: LineOfSight = %BBEGLineOfSight
@onready var PlayerProximityDetector: LineOfSight = %PlayerProximityDetector
@onready var PathFinder: NavigationAgent2D = %Pathfinder
@onready var InvestigateDuration: Timer = $InvestigateDuration

func _enter(_previous_state: State) -> void:
	print("Investigating")
	owner.Speed = InvestigateSpeed
	BBEGLineOfSight.ViewAngle = 180
	owner.LastKnownPlayerPosition += get_tree().get_first_node_in_group("Player").velocity
	PathFinder.target_position = owner.LastKnownPlayerPosition
	InvestigateDuration.start()


func _physics_update(_delta:float) -> void:
	if BBEGLineOfSight._has_line_of_sight() or PlayerProximityDetector._has_line_of_sight(): state_machine._change_state("Chase")

	if PathFinder.is_target_reached(): state_machine._change_state("Search")


func _on_investigate_duration_timeout() -> void:
	state_machine._change_state("Search")
