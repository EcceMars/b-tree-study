class_name MoveToTask
extends BTNode

var target:Vector2 = -Vector2.ONE

func tick(uid:int, blackboard:Dictionary)->Status:
	target = blackboard.get("target_position", -Vector2.ONE)
	if target == -Vector2.ONE:
		return Status.FAILURE
	REG.ACT.move_to(uid, target)
	var mov:MovementComponent = REG.get_component(uid, REG.CFLAGS.MOVEMENT)
	if mov and mov.at.grid_position.distance_to(target) < REG.SCALE:
		return Status.SUCCESS
	return Status.RUNNING
