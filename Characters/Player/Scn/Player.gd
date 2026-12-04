extends CharacterBody2D

@export var max_speed: float = 125.0

@export_category("Appendage Health Variables")
@export var appendage_max_health: Dictionary = {"Head": 5, "LeftArm": 6, "RightArm": 6, "LeftLeg": 8, "RightLeg": 8}
@export_enum("Healthy", "Injured", "Disabled") var HeadHealth: String = "Healthy"
@export_enum("Healthy", "Injured", "Disabled") var LeftArmHealth: String = "Healthy"
@export_enum("Healthy", "Injured", "Disabled") var RightArmHealth: String = "Healthy"
@export_enum("Healthy", "Injured", "Disabled") var LeftLegHealth: String = "Healthy"
@export_enum("Healthy", "Injured", "Disabled") var RightLegHealth: String = "Healthy"

var speed: float
var appendage_health: Dictionary

func _ready() -> void:
	appendage_health = appendage_max_health


func _physics_process(_delta: float) -> void:
	if HeadHealth == "Disabled": get_tree().quit()
	speed = max_speed
	var dir: Vector2 = Input.get_vector("left", "right", "up", "down")
#region Lowers speed depending on damage to legs
	if dir:
		match LeftLegHealth:
			"Injured":
				speed -= max_speed * 0.25
			"Disabled":
				speed -= max_speed * 0.5
		match  RightLegHealth:
			"Injured":
				speed -= max_speed * 0.25
			"Disabled":
				speed -= max_speed * 0.5
		if LeftLegHealth == "Disabled" and RightLegHealth == "Disabled": speed = max_speed * 0.01 #So that the player can still move if both are disabled, preventing a softlock
#endregion

	velocity = dir * speed

	move_and_slide()
