class_name EatTask
extends BTNode

func tick(uid:int, blackboard:Dictionary)->Status:
	if blackboard["target_uid"] < 0:
		return Status.FAILURE
	var mov_component:MovementComponent = REG.get_component(uid, REG.CFLAGS.MOVEMENT)
	if not mov_component:
		return Status.FAILURE
	
	if mov_component.at.world_position.distance_to(blackboard["target_position"]) < REG.SCALE:
		REG.ACT.eat(uid, blackboard["target_uid"])
		return Status.SUCCESS
	return Status.RUNNING
