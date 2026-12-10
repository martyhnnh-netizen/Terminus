extends State #Player Idle State


func _enter(_previous_state: State) -> void:
	state_machine.anim_player.play(owner.HealthState + "MoveIdle")


func _physics_update(_delta:float) -> void:
	var Direction: Vector2 = Input.get_vector("left", "right", "up", "down")
	if Direction: state_machine._change_state("Move")
