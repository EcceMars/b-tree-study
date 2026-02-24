class_name BTNode
extends RefCounted
enum Status { SUCCESS, FAILURE, RUNNING }

func tick(_uid:int, _blackboard:Dictionary)->Status: return Status.FAILURE
func _to_string()->String: return "BTNode"

class Sequence extends BTNode:
	var children:Array[BTNode] = []
	#var _current:int = 0
	
	func _init(_children:Array[BTNode])->void:
		children = _children
	
	## Will check if any child is not successful
	func tick(uid:int, blackboard:Dictionary)->Status:
		for child:BTNode in children:
			var status:Status = child.tick(uid, blackboard)
			if status != Status.SUCCESS: return status
		return Status.SUCCESS
class Selector extends BTNode:
	var children:Array[BTNode] = []
	
	func _init(_children:Array[BTNode])->void:
		children = _children
	
	## Will check if any child is not a failure
	func tick(uid:int, blackboard:Dictionary)->Status:
		for child:BTNode in children:
			var status:Status = child.tick(uid, blackboard)
			if status != Status.FAILURE: return status
		return Status.FAILURE
class Routine extends Sequence:
	var priority:int = 0
	var blackboard:Dictionary = {}
	
	func _init(_children:Array[BTNode], _priority:int = 0)->void:
		super(_children)
		priority = _priority
	
	func reset()->void:
		blackboard.clear()
