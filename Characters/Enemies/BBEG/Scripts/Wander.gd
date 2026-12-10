extends State #BBEG Wander State

@export var WanderSpeed: float = 50.0

@onready var PathFinder: NavigationAgent2D = %Pathfinder
@onready var WanderCooldown: Timer = $WanderCooldown
@onready var WanderDuration: Timer = $WanderDuration
@onready var WanderLineOfSight: LineOfSight = %WanderLineOfSight


func _ready() -> void:
	PathFinder.target_reached.connect(_wander_cooldown)


func _enter(_previous_state: State) -> void:
	owner.Speed = WanderSpeed
	await get_tree().create_timer(1.0).timeout
	_pick_new_wander_position()


func _pick_new_wander_position() -> void:
	if state_machine.current_state != self: return
	var MapRID: RID = PathFinder.get_navigation_map()

	var WanderPosition: Vector2 = NavigationServer2D.map_get_random_point(MapRID, 2, false)
	PathFinder.target_position = WanderPosition


func _physics_update(_delta:float) -> void:
	WanderLineOfSight.ViewDirection = owner.Direction
	


func _wander_cooldown() -> void:
	WanderCooldown.start()


func _on_wander_cooldown_timeout() -> void:
	_pick_new_wander_position()


func _on_wander_duration_timeout() -> void:
	_pick_new_wander_position()


func _exit(_next_state: State) -> void:
	WanderCooldown.stop()
	WanderDuration.stop()
