extends State #BBEG Search State

@export var SearchSpeed: float = 75.0
@export var SearchRadius: float = 150.0

@onready var BBEGLineOfSight: LineOfSight = %BBEGLineOfSight
@onready var PlayerProximityDetector: LineOfSight = %PlayerProximityDetector
@onready var PathFinder: NavigationAgent2D = %Pathfinder


var PointsSearched: int
var LastKnownPosition: Vector2

func _ready() -> void:
	PathFinder.target_reached.connect(_search_cooldown)


func _enter(_previous_state: State) -> void:
	print("Searching")
	owner.Speed = SearchSpeed
	BBEGLineOfSight.ViewAngle = 180.0
	PointsSearched = 0
	LastKnownPosition = owner.LastKnownPlayerPosition


func _pick_new_search_position() -> void:
	if state_machine.current_state != self or PointsSearched >= 5: return
	var MapRID: RID = PathFinder.get_navigation_map()
	var SearchPosition: Vector2

#region Searches Near the last known position first, then searches around it
	if PointsSearched == 0:
		SearchPosition = NavigationServer2D.map_get_closest_point(MapRID, LastKnownPosition)

	else:
		var WantedSearchPosition: Vector2 = owner.global_position + Vector2(randf_range(40.0, SearchRadius), randf_range(40, SearchRadius))
		WantedSearchPosition.x *= 1 if randi_range(0, 1) == 0 else -1; WantedSearchPosition.y *= 1 if randi_range(0, 1) == 0 else -1
		SearchPosition = NavigationServer2D.map_get_closest_point(MapRID, WantedSearchPosition)
#endregion


	PathFinder.target_position = SearchPosition
	_search_cooldown()


func _search_cooldown() -> void:
	var XCount: float = -1.04
	var YCount: float = -1.04
	for XDirection in range(50):
		XCount += 0.04
		YCount = -1.04
		for YDirection in range(50):
			YCount += 0.04
			if XCount == 0 and YCount == 0: continue
			BBEGLineOfSight.ViewDirection = Vector2(XCount, YCount)
	_on_search_cooldown_timeout()


func _on_search_cooldown_timeout() -> void:
	PointsSearched += 1
	print("Searching Next Point Now")
	_pick_new_search_position()


func _physics_update(_delta:float) -> void:
	if BBEGLineOfSight._has_line_of_sight() or PlayerProximityDetector._has_line_of_sight(): state_machine._change_state("Chase")
