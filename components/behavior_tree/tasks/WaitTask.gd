class_name WaitTask
extends BTNode

var wait_time:float = 1.0

func _init(_wait:float)->void:
	wait_time = _wait
func tick(_uid:int, _blackboard:Dictionary)->Status:
	if wait_time > 0:
		wait_time -= REG.tick
		return Status.RUNNING
	return Status.SUCCESS
