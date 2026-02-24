class_name FindTask
extends BTNode

var what:MemoryComponent.MemoryType = MemoryComponent.MemoryType.CURIOSITY

func _init(_what:MemoryComponent.MemoryType)->void:
	what = _what

func tick(uid:int, blackboard:Dictionary)->Status:
	var mem:MemoryComponent = REG.get_component(uid, REG.CFLAGS.MEMORY)
	if not mem: return Status.FAILURE
	
	REG.ACT.look_forward(uid)
	var food_in_mind:Dictionary = mem.get_all_related_memories(MemoryComponent.MemoryType.FOOD)
	if not food_in_mind:
		return Status.FAILURE
	var in_memory:MemoryComponent.MemoryEntry = mem.get_closest_of(what)
	if not in_memory:
		return Status.FAILURE
	blackboard["target_pos"] = in_memory.last_position
	blackboard["target_uid"] = in_memory.mem_id
	return Status.SUCCESS
