class_name DrinkTask
extends BTNode

func tick(uid:int, blackboard:Dictionary)->Status:
	var mov_component:MovementComponent = REG.get_component(uid, REG.CFLAGS.MOVEMENT)
	if not mov_component:
		return Status.FAILURE
	
	if mov_component.at.world_position.distance_to(blackboard["target_position"]) < REG.SCALE:
		REG.ACT.drink(uid, randi_range(40, 80))
		return Status.SUCCESS
	return Status.RUNNING
