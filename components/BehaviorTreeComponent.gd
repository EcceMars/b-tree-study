class_name BehaviorTreeComponent
extends BaseComponent

var queue:Array[BTNode.Routine]

func _init()->void:
	_set_flag()

func push(routine:BTNode.Routine)->void:
	if not routine: return
	
	routine.reset()
	queue.append(routine)
	queue.sort_custom(func(a:BTNode.Routine, b:BTNode.Routine)->bool: return a.priority > b.priority)
	print(queue)
	
func tick(uid:int)->void:
	if queue.is_empty(): return
	
	var front:BTNode.Routine = queue[0]
	var status:BTNode.Status = front.tick(uid, front.blackboard)
	if status != BTNode.Status.RUNNING:
		queue.pop_front()
func _to_string()->String:
	return get_script().get_global_name() + ": " + str(queue)
