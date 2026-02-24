class_name StatusSystem
extends BaseSystem

func update()->void:
	for uid:int in REG.get_entities_by(REG.CFLAGS.STATUS):
		var stats:StatusComponent = REG.get_component(uid, REG.CFLAGS.STATUS)
		if not stats: continue
		if not stats.is_alive: continue
	
		check_vitals(uid)
		apply_passive_fx(stats)
func apply_passive_fx(stats:StatusComponent)->void:
	stats.energy.modify(stats.energy.regen_factor)
	stats.hunger.modify(stats.hunger.regen_factor)
	stats.thirst.modify(stats.thirst.regen_factor)
	
	if stats.hunger.ratio() > 0.3 and stats.thirst.ratio() > 0.3:
		stats.blood.modify(stats.blood.regen_factor)
	else:
		stats.blood.hurt(0.01)
func check_vitals(uid:int)->void:
	var stats:StatusComponent = REG.get_component(uid, REG.CFLAGS.STATUS)
	if not stats: return
	
	var b_tree:BehaviorTreeComponent = REG.get_component(uid, REG.CFLAGS.BEHAV_TREE)
	if not b_tree: return
	
	var state:StatusComponent.Status = stats.check_stats()
	match state:
		StatusComponent.Status.HUNGRY:
			var hunger:ConditionHunger = ConditionHunger.new()
			b_tree.push(hunger.evaluate(uid))
		StatusComponent.Status.THIRSTY:
			var thirst:ConditionThirst = ConditionThirst.new()
			b_tree.push(thirst.evaluate(uid))
func die(uid:int)->void:
	REG.ACT.die(uid)
func faint(uid:int)->void:
	var movement:MovementComponent = REG.get_component(uid, REG.CFLAGS.MOVEMENT)
	if movement and movement.movable:
		movement.movable.clear()
