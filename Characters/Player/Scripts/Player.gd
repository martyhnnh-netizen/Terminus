extends CharacterBody2D

@export var shadow_viewport: SubViewport
@export var max_speed: float = 125.0

@export_category("Appendage Health Variables")
@export_enum("Healthy", "Injured", "Critical") var HealthState: String = "Healthy"
@export var AppendageMaxHealth: Dictionary = {"Head": 4, "LeftArm": 6, "RightArm": 6, "LeftLeg": 8, "RightLeg": 8}

#region Controls Blood Emitters and healthstates of appendanges
@export_enum("Healthy", "Injured", "Disabled") var HeadHealth: String = "Healthy":
	set(value):
		HeadHealth = value
		AppendageHealthStates[0] = HeadHealth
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
		AppendageHealthStates[1] = LeftArmHealth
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
		AppendageHealthStates[2] = RightArmHealth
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
		AppendageHealthStates[3] = LeftLegHealth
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
		AppendageHealthStates[4] = RightLegHealth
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
@onready var state_machine: StateMachine = %StateMachine

var speed: float
var Directions: Array[String] = ["Left", "Up"]
var AppendageHealth: Dictionary
var AppendageHealthStates: Array[String] = ["Healthy", "Healthy", "Healthy", "Heatlhy", "Healthy"]


func _ready() -> void:
	flashlight.shadow_viewport = shadow_viewport
	await get_tree().process_frame
	camera.make_current()
	AppendageHealth = AppendageMaxHealth.duplicate()


func _physics_process(_delta: float) -> void:
	if AppendageHealthStates.count("Injured") >= 2: HealthState = "Injured"
	elif AppendageHealthStates.count("Disabled") >= 2 or AppendageHealthStates[0] == "Injured": HealthState = "Critical"
	else: HealthState = "Healthy"
	if HeadHealth == "Disabled": get_tree().quit()

	move_and_slide()


func _damage(damage: int) -> void:
	var Appendage: String = _pick_appendage()

	AppendageHealth[Appendage] -= damage

	if AppendageHealth[Appendage] == 0:
		match Appendage:
			"Head": HeadHealth = "Disabled"
			"LeftArm": LeftArmHealth = "Disabled"
			"RightArm": RightArmHealth = "Disabled"
			"LeftLeg": LeftLegHealth = "Disabled"
			"RightLeg": RightLegHealth = "Disabled"
	elif AppendageHealth[Appendage] <= AppendageMaxHealth[Appendage] / 2:
		match Appendage:
			"Head": HeadHealth = "Head"
			"LeftArm": LeftArmHealth = "Injured"
			"RightArm": RightArmHealth = "Injured"
			"LeftLeg": LeftLegHealth = "Injured"
			"RightLeg": RightLegHealth = "Injured"
	else:
		match Appendage:
			"Head": HeadHealth = "Healthy"
			"LeftArm": LeftArmHealth = "Healthy"
			"RightArm": RightArmHealth = "Healthy"
			"LeftLeg": LeftLegHealth = "Healthy"
			"RightLeg": RightLegHealth = "Healthy"


func _pick_appendage() -> String:
	var AppendagePicker: float = randf_range(0, 1)
	var Appendage: String
	
	if AppendagePicker <= 0.1: Appendage = "Head"
	elif AppendagePicker <= 0.2: Appendage = "LeftArm"
	elif AppendagePicker <= 0.4: Appendage = "RightArm"
	elif AppendagePicker <= 0.7: Appendage = "LeftLeg"
	else: Appendage = "RightLeg"

	if Appendage == "Head" and AppendageHealth["Head"] == 0: return Appendage

	if AppendageHealth[Appendage] == 0: Appendage = _pick_appendage()

	return Appendage
