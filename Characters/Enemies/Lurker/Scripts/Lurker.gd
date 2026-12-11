extends CharacterBody2D

@export var Speed: float = 50

@onready var pathfinder: NavigationAgent2D = %Pathfinder

var Tolerance: float = 1.0
var Pushing: bool = false
var PushingBodies: Array[Node2D]

var player: CharacterBody2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	pathfinder.target_position = player.global_position


func _physics_process(_delta: float) -> void:
	if pathfinder.is_target_reached() and not Pushing: return

#region Shoves it away from colliding objects
	if Pushing:
		var PushDirection: Vector2 = Vector2.ZERO
		for body: Node2D in PushingBodies:
			PushDirection += -global_position.direction_to(body.global_position)
		velocity = PushDirection * Speed * 2
#endregion
	else:
		var NextPos: Vector2 = pathfinder.get_next_path_position()
		look_at(NextPos)
		velocity = global_position.direction_to(NextPos) * Speed * Tolerance

	move_and_slide()


func _on_path_calculate_cooldown_timeout() -> void:
	if global_position.distance_to(player.global_position) <= pathfinder.target_desired_distance: return
	pathfinder.target_position = player.global_position


#region Push Logic
func _on_jam_detector_body_entered(body: Node2D) -> void:
	if body == self: return
	Pushing = true
	PushingBodies.append(body)


func _on_jam_detector_body_exited(body: Node2D) -> void:
	PushingBodies.erase(body)
	if PushingBodies.size() == 0: Pushing = false


func _on_jam_detector_area_entered(area: Area2D) -> void:
	Pushing = true
	PushingBodies.append(area)


func _on_jam_detector_area_exited(area: Area2D) -> void:
	PushingBodies.erase(area)
	if PushingBodies.size() == 0: Pushing = false
#endregion

var Index: int
#region Damages Player and updates Appendage health and health states
func _on_hurt_box_body_entered(body: Node2D) -> void:
	body._damage(1)
