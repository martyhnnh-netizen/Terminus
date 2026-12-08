extends CharacterBody2D

@export var shadow_viewport: SubViewport
@export var max_speed: float = 125.0

@export_category("Appendage Health Variables")
@export var appendage_max_health: Dictionary = {"Head": 5, "LeftArm": 6, "RightArm": 6, "LeftLeg": 8, "RightLeg": 8}

#region Controls Blood Emitters and healthstates of appendanges
@export_enum("Healthy", "Injured", "Disabled") var HeadHealth: String = "Healthy":
	set(value):
		HeadHealth = value
		if not is_inside_tree(): await ready
		match HeadHealth:
			"Healthy":
				head_blood_emitter.hide()
				head_blood_emitter.emitting = false
			"Injured":
				head_blood_emitter.show()
				head_blood_emitter.emitting = true
				head_blood_emitter.amount = 1
			"Disabled":
				head_blood_emitter.show()
				head_blood_emitter.emitting = true
				head_blood_emitter.amount = 3
@export_enum("Healthy", "Injured", "Disabled") var LeftArmHealth: String = "Healthy":
	set(value):
		LeftArmHealth = value
		if not is_inside_tree(): await ready
		match LeftArmHealth:
			"Healthy":
				left_arm_blood_emitter.hide()
				left_arm_blood_emitter.emitting = false
			"Injured":
				left_arm_blood_emitter.show()
				left_arm_blood_emitter.emitting = true
				left_arm_blood_emitter.amount = 1
			"Disabled":
				left_arm_blood_emitter.show()
				left_arm_blood_emitter.emitting = true
				left_arm_blood_emitter.amount = 3
@export_enum("Healthy", "Injured", "Disabled") var RightArmHealth: String = "Healthy":
	set(value):
		RightArmHealth = value
		if not is_inside_tree(): await ready
		match RightArmHealth:
			"Healthy":
				right_arm_blood_emitter.hide()
				right_arm_blood_emitter.emitting = false
			"Injured":
				right_arm_blood_emitter.show()
				right_arm_blood_emitter.emitting = true
				right_arm_blood_emitter.amount = 1
			"Disabled":
				right_arm_blood_emitter.show()
				right_arm_blood_emitter.emitting = true
				right_arm_blood_emitter.amount = 3
@export_enum("Healthy", "Injured", "Disabled") var LeftLegHealth: String = "Healthy":
	set(value):
		LeftLegHealth = value
		if not is_inside_tree(): await ready
		match LeftLegHealth:
			"Healthy":
				left_leg_blood_emitter.hide()
				left_leg_blood_emitter.emitting = false
			"Injured":
				left_leg_blood_emitter.show()
				left_leg_blood_emitter.emitting = true
				left_leg_blood_emitter.amount = 1
			"Disabled":
				left_leg_blood_emitter.show()
				left_leg_blood_emitter.emitting = true
				left_leg_blood_emitter.amount = 3
@export_enum("Healthy", "Injured", "Disabled") var RightLegHealth: String = "Healthy":
	set(value):
		RightLegHealth = value
		if not is_inside_tree(): await ready
		match RightLegHealth:
			"Healthy":
				right_leg_blood_emitter.hide()
				right_leg_blood_emitter.emitting = false
			"Injured":
				right_leg_blood_emitter.show()
				right_leg_blood_emitter.emitting = true
				right_leg_blood_emitter.amount = 1
			"Disabled":
				right_leg_blood_emitter.show()
				right_leg_blood_emitter.emitting = true
				right_leg_blood_emitter.amount = 3
#endregion

#region Appendage Blood Emitters
@onready var head_blood_emitter: GPUParticles2D = %HeadBloodEmitter
@onready var left_arm_blood_emitter: GPUParticles2D = %LeftArmBloodEmitter
@onready var right_arm_blood_emitter: GPUParticles2D = %RightArmBloodEmitter
@onready var left_leg_blood_emitter: GPUParticles2D = %LeftLegBloodEmitter
@onready var right_leg_blood_emitter: GPUParticles2D = %RightLegBloodEmitter
#endregion

@onready var camera: Camera2D = %Camera
@onready var flashlight: ColorRect = %Flashlight

var speed: float
var appendage_health: Dictionary


func _ready() -> void:
	flashlight.shadow_viewport = shadow_viewport
	await get_tree().process_frame
	camera.make_current()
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
		if LeftLegHealth == "Disabled" and RightLegHealth == "Disabled": speed = max_speed * 0.075 #So that the player can still move if both are disabled, preventing a softlock
#endregion

	velocity = dir * speed

	move_and_slide()
