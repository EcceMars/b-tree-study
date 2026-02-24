class_name ConditionThirst
extends BTNode

const THRESHOLD:float = 0.5
const PRIORITY:int = 5

func evaluate(uid:int)->Sequence:
	var status:StatusComponent = REG.get_component(uid, REG.CFLAGS.STATUS)
	if not status or not status.hunger: return null
	if not status.hunger.check_vital(THRESHOLD): return null
	
	return Routine.new([
		Sequence.new([FindTask.new(MemoryComponent.MemoryType.WATER), MoveToTask.new(), DrinkTask.new()]),
		Sequence.new([WanderTask.new(), WaitTask.new(2.0)])]
		)
