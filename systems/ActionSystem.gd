class_name ActionSystem
extends BaseSystem

## Wait timer associated to entities.
## If an action must override the wait time, it just needs to reuse the position at uid.
var _wait_timers:Dictionary[int, float] = {}

func update()->void:
	for uid:int in _wait_timers.keys():
		_wait_timers[uid] -= REG.DELTA
		if _wait_timers[uid] <= 0.0:
			_wait_timers.erase(uid)
## Returns true if [param uid] is currently in a wait state.
func is_waiting(uid:int)->bool:
	return _wait_timers.has(uid)

## -------------------- ACTIONS -------------------- ##
## Request an entity to move to [param grid_target]
func move_to(uid:int, grid_target:Vector2i, local:bool = false)->bool:
	if is_waiting(uid): return false
	
	var mov_component:MovementComponent = REG.get_component(uid, REG.CFLAGS.MOVEMENT)
	if not mov_component: return false
	
	var MOV_SYS:MovementSystem = REG.get_system(MovementSystem)
	if not MOV_SYS: return false
	
	if local:
		var current_posi:Vector2i = mov_component.at.grid_position
		grid_target += current_posi
	MOV_SYS.add_move(uid, grid_target)
	
	# Checks if the new target was added to the path
	return mov_component.has_target
func look_forward(uid:int)->void:
	if is_waiting(uid): return
	
	var mem_component:MemoryComponent = REG.get_component(uid, REG.CFLAGS.MEMORY)
	if not mem_component: return
	
	mem_component.look(uid, REG.tick)
func eat(uid:int, food_uid:int)->bool:
	return true
func drink(uid:int, AMOUNT:float)->void:
	var status:StatusComponent = REG.get_component(uid, REG.CFLAGS.STATUS)
	if not status: return
	
	status.check_stats()
	
	if status.thirst and status.is_conscious:
		status.thirst.recover(AMOUNT)
## Prevents the entity from issuing new move commands for [param duration] seconds.
func wait(uid:int, duration:float = 1.0)->void:
	_wait_timers[uid] = duration
