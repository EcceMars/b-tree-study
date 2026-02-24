class_name BehaviorTreeSystem
extends BaseSystem

func update()->void:
	for uid:int in REG.get_entities_by(REG.CFLAGS.BEHAV_TREE):
		var b_tree:BehaviorTreeComponent = REG.get_component(uid, REG.CFLAGS.BEHAV_TREE)
		if b_tree.blackboard.get("needs"):
			print(b_tree.blackboard.needs)
