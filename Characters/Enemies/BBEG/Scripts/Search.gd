extends State #BBEG Search State

@export var SearchSpeed: float = 75.0

@onready var BBEGLineOfSight: LineOfSight = %BBEGLineOfSight
@onready var PlayerProximityDetector: LineOfSight = %PlayerProximityDetector
@onready var PathFinder: NavigationAgent2D = %Pathfinder
@onready var SearchDuration: Timer = $SearchDuration
@onready var SearchCooldown: Timer = $SearchCooldown

func _ready() -> void:
	PathFinder.target_reached.connect(_search_cooldown)


func _enter(_previous_state: State) -> void:
	owner.Speed = SearchSpeed


func _pick_new_search_position() -> void:
	if state_machine.current_state != self: return
	var MapRID: RID = PathFinder.get_navigation_map()

	var SearchPosition: Vector2 = NavigationServer2D.map_get_random_point(MapRID, 2, false)
	PathFinder.target_position = SearchPosition


func _search_cooldown() -> void:
	SearchCooldown.start()


func _on_search_duration_timeout() -> void:
	_pick_new_search_position()


func _on_search_cooldown_timeout() -> void:
	_pick_new_search_position()


func _physics_update(_delta:float) -> void:
	if BBEGLineOfSight._has_line_of_sight() or PlayerProximityDetector._has_line_of_sight(): state_machine._change_state("Chase")
