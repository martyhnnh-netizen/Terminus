extends State #BBEG Wander State

@export var WanderSpeed: float = 50.0



@onready var PathFinder: NavigationAgent2D = %Pathfinder
@onready var WanderCooldown: Timer = $WanderCooldown
@onready var WanderDuration: Timer = $WanderDuration
@onready var PlayerDetectorVerifier: RayCast2D = %PlayerDetectorVerifier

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


func _wander_cooldown() -> void:
	WanderCooldown.start()


func _on_wander_cooldown_timeout() -> void:
	_pick_new_wander_position()


func _on_wander_duration_timeout() -> void:
	_pick_new_wander_position()


func _on_player_detector_body_entered(body: Node2D) -> void:
	PlayerDetectorVerifier.target_position = owner.to_local(body.global_position)
	PlayerDetectorVerifier.force_raycast_update()
	if PlayerDetectorVerifier.is_colliding():
		var Collider: Node2D = PlayerDetectorVerifier.get_collider()
		print(Collider)
		if Collider.is_in_group("Player"):
			state_machine._change_state("Chase")


func _exit(_next_state: State) -> void:
	WanderCooldown.stop()
	WanderDuration.stop()


func _on_player_detector_area_entered(area: Area2D) -> void:
	PlayerDetectorVerifier.target_position = owner.to_local(area.global_position)
	PlayerDetectorVerifier.force_raycast_update()
	if PlayerDetectorVerifier.is_colliding():
		var Collider: Node2D = PlayerDetectorVerifier.get_collider()
		if Collider.is_in_group("Player"):
			state_machine._change_state("Chase")
