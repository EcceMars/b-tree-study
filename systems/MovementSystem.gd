## Processes movement of entities
class_name MovementSystem
extends BaseSystem

const MOV_TYPES = MovementComponent.TYPE
const FRAME_LIMIT:float = REG.NORMAL_UPDATE_LEN * 3
const MOV_FRAME_LEN:float = REG.NORMAL_UPDATE_LEN
var frame:float = 0.0

enum MoveState {
	INVALID,		## Can't move
	BLOCKED,		## Path is blocked
	STOPPED,		## No movement target
	MOVING		## Actively moving along path
	}

## Dictionary of grid position, [entity id and [enum MOV_TYPES]]
var held_positions:Dictionary[Vector2i, Dictionary] = {}

func update()->void:
	var at_pos_entities:Array = REG.get_entities_by(REG.CFLAGS.POSITION)
	_update_grid_obj(at_pos_entities)
	
	frame += REG.DELTA
	for uid:int in REG.get_entities_by(REG.CFLAGS.MOVEMENT):
		var mov_component:MovementComponent = REG.get_component(uid, REG.CFLAGS.MOVEMENT)
		var move_state:MoveState = _get_move_state(uid, mov_component)
		match(move_state):
			MoveState.MOVING:
				_process_movement(mov_component)
			MoveState.BLOCKED, MoveState.INVALID:
				_clear_movement(mov_component)
	if frame >= FRAME_LIMIT:
		frame = 0.0
## Forces a new conditioned position
func add_move(uid:int, target:Vector2)->bool:
	var mov_component:MovementComponent = REG.get_component(uid, REG.CFLAGS.MOVEMENT)
	if not mov_component: return false
	
	var current_posi:Vector2i = _world_to_grid(mov_component.at.world_position)
	var next_posi:Vector2i = _world_to_grid(target)
	var tile_data:Dictionary = held_positions.get(target, {})
	
	var check:bool = false
	
	# If there is nothing registered at the next position
	if not tile_data:
		check = true
	elif tile_data:
		# If the position was registered preemptively
		if uid == tile_data.uid:
			check = true
		else:
			# If type of movement falls under the movement blocking table
			check = _movement_type_blockage(mov_component.move_type, tile_data[1])
	# If the new position is actually new
	check = current_posi != next_posi
	
	# Passed
	if check:
		mov_component.path = [next_posi]
		mov_component.has_target = true
	return check
func _get_move_state(uid:int, mov_component:MovementComponent)->MoveState:
	if not mov_component.path:
		mov_component.has_target = false
		return MoveState.STOPPED
	
	var grid_target:Vector2i = mov_component.path[0]
	if not _can_enter(mov_component, grid_target):
		return MoveState.BLOCKED
	
	# Checks if another solid entity, with the same type of movement
	if held_positions.has(grid_target):
		var position_data:Dictionary = held_positions[grid_target]
		# An entity should not be blocked trying to move to an empty tile (but it being already on the next tile may already have been calculated by the system)
		if position_data.uid != uid:
			if _movement_type_blockage(mov_component.move_type, position_data[1]):
				return MoveState.BLOCKED
	if not _can_enter(mov_component, grid_target):
		return MoveState.BLOCKED
	return MoveState.MOVING
func _process_movement(mov_component:MovementComponent)->void:
	# TEST: if _process_movement is only called with MoveState.MOVING, should path.is_empty be called
	var target_posi:Vector2i = mov_component.path[0]
	var current_posf:Vector2 = mov_component.at.world_position
	var target_posf:Vector2 = Vector2(target_posi)
	
	# Update facing direction
	var x_diff:float = target_posf.x - current_posf.x
	if not is_zero_approx(x_diff):
		mov_component.faces_right = x_diff > 0
	# Move toward target
	var step:Vector2 = current_posf.move_toward(target_posf, mov_component.speed)
	mov_component.at.world_position = step
	mov_component.at.grid_position = _world_to_grid(step)

	# Check if we've reached the waypoint
	if current_posf.distance_to(target_posf) < 0.01:
		mov_component.path.pop_front()
	mov_component.at.grid_position = _world_to_grid(mov_component.at.world_position)
## TODO: must be implemented after the TERRAINSTORE and TerrainRegistry are done
func _can_enter(_mov_component:MovementComponent, _grid_target:Vector2i)->bool:
	return true
func _clear_movement(mov_component:MovementComponent)->void:
	mov_component.path.clear()
## Compares two movement types, if [param type_b] is of [enum MOV_TYPES.OBSTACLE] (such as a wall or a tree), this function will test for [param type_a] being of a selection of conditioned movement types.
func _movement_type_blockage(type_a:MOV_TYPES, type_b:MOV_TYPES = MOV_TYPES.OBSTACLE)->bool:
	# In all cases, equal types block each other
	if type_a == type_b: return true
	match type_a:
		MOV_TYPES.AIR, MOV_TYPES.PHASE: return false		# Airborne and phasing entities can only their own type
		MOV_TYPES.GROUND, MOV_TYPES.WATER:
			return (type_b != MOV_TYPES.AMPHIBIAM) or (type_b != MOV_TYPES.OBSTACLE)		# Amphibiam types may enter both water or ground, blocking the passage of the respective movement types
	return false
func _update_grid_obj(mov_ent_arr:Array[int])->void:
	held_positions.clear()
	for uid:int in mov_ent_arr:
		var at:PositionComponent = REG.get_component(uid, REG.CFLAGS.POSITION)
		var mov_component:MovementComponent = REG.get_component(uid, REG.CFLAGS.MOVEMENT)
		# A tree has no mov_type, but is solid, which will mark the position as OBSTACLE
		var mov_type:MOV_TYPES = MOV_TYPES.OBSTACLE if not mov_component else mov_component.move_type
		if at:
			var grid_posi:Vector2i = at.grid_position
			if at.solid: held_positions[grid_posi] = { 'uid': uid, 'type': mov_type	}
			else: held_positions[grid_posi] = { 'uid': uid, 'type': MOV_TYPES.EMPTY	}
func _world_to_grid(position:Vector2)->Vector2i:
	var factor:float = REG.SCALE
	var snapped_pos:Vector2 = position.snapped(Vector2(factor, factor))
	return Vector2i(snapped_pos).clamp(
		Vector2i.ZERO, 
		Vector2i(REG.WIDTH -1, REG.HEIGHT -1) * REG.SCALE
	)
