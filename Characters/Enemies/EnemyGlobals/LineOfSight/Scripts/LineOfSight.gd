extends Node2D
class_name LineOfSight

@export_category("Line of Sight Variables")
@export var SoundBased: bool = false
@export var ViewAngle: float
@export var ViewLength: float
@export var ViewDirection: Vector2 = Vector2.UP

var HalfAngleRadians: float
var Target: Node2D
var TargetConfirmer: RayCast2D

func _ready() -> void:
	TargetConfirmer = RayCast2D.new()
	TargetConfirmer.set_collision_mask_value(3, true); TargetConfirmer.set_collision_mask_value(4, true)
	add_child(TargetConfirmer)
	HalfAngleRadians = deg_to_rad(ViewAngle/2)
	Target = get_tree().get_first_node_in_group("Player")


func _physics_process(_delta: float) -> void:
	ViewDirection = owner.Direction
	if not _is_in_cone(): return


#region Checks to see if player is within view angle
func _is_in_cone() -> bool:
	var TargetPosition: Vector2 = to_local(Target.global_position)
	var AngleToTarget: float = ViewDirection.angle_to(TargetPosition)

	return abs(AngleToTarget) <= HalfAngleRadians and global_position.distance_to(Target.global_position) <= ViewLength
#endregion


#region Checks to see if character has direct line of sight to player within view angle(If sound based, just checks if player idle or not)
func _has_line_of_sight() -> bool:
	if not _is_in_cone(): return false

	TargetConfirmer.target_position = to_local(Target.global_position)

	if SoundBased: return Target.state_machine.current_state.name != "Idle"

	TargetConfirmer.force_raycast_update()
	var Collider: Node2D = TargetConfirmer.get_collider()
	if not Collider: return false
	return Collider.is_in_group("Player")
#endregion
