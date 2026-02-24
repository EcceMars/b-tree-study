## Stores what an entity has perceived and remembers about the world.
## Updated by [BehaviorSystem] at a frequency determined by the active behavior.
## Entries are evicted by age (lowest [member MemoryEntry.last_tick]) when
## [member focus_limit] is reached.
class_name MemoryComponent
extends BaseComponent

## Stabilishes information about the vision range of the owner of this component. This should be moved, maybe.
var VISION:Dictionary = {
	'range': 10.0 * REG.SCALE,		## Front range
	'width': 5.0 * REG.SCALE,		## Peripheral range
	'back_offset': 0.01 * REG.SCALE	## How far back the entity can see (this can replace hearing, if none is implemented)
	}
## [member REG.tick] value of the last perception update for this entity.
var last_tick:int = 0

## For now, there is only the need to record where and roughly when something was sighted
enum MemoryType {
	CURIOSITY,	## Standard memory (will not be taken into account for now)
	
	FOOD,		## Where food was
	FRIEND,		## Where an allied entity was
	HOME,		## Where is the origin of this entity
	THREAT,		## Where something dangerous was
	WATER,		## Where a source of water was last seen
	WOOD			## Where a tree was
	}

## List of [MemoryEntries] arranged by their type, then possible uid
var ENTRIES:Dictionary[MemoryType, Dictionary] = {}
var _focus_limit:int = 32
## Holds the tail of each memory type for easy forgeting
var _mem_tail:Dictionary[MemoryType, MemoryEntry] = {}

## [param focus] describes how much slots this [MemoryCompoment] can hold.
## [param _range] descibes how much further forward the entity can see (perceive).
## [param _width] describes the vision peripheral range.
func _init(
	ini_pos:Vector2 = -Vector2.ONE,
	focus:int = _focus_limit,
	_range:float = VISION.range,
	width:float = VISION.width
	)->void:
		_set_flag()
		_focus_limit = focus
		VISION.range = _range
		VISION.width = width
		
		var home_mem:MemoryEntry = MemoryEntry.new()
		home_mem.type = MemoryType.HOME
		home_mem.last_position = ini_pos
		ENTRIES[MemoryType.HOME] = { -1: home_mem }
## Forces the entity to scan its immediate surroundings and update memory
## with all visible entities. Returns array of newly discovered uids.
func look(owner_uid:int, current_tick:int)->Array[int]:
	var updated_uids:Array[int] = []
	var mov:MovementComponent = REG.get_component(owner_uid, REG.CFLAGS.MOVEMENT)
	if not mov:
		return updated_uids
	
	var vision_triangle:Triangle2D = _build_vision_triangle(mov)

	# Get all entities with visual components (visible things)
	var visible_uids:Array[int] = REG.get_entities_by(REG.CFLAGS.VISUAL)
	for target_uid:int in visible_uids:
		if target_uid == owner_uid:
			continue  # Skip self
		
		var visual_component:VisualComponent = REG.get_component(target_uid, REG.CFLAGS.VISUAL)
		if not visual_component:
			continue
		
		if not vision_triangle.has_point(visual_component.sprite.position):
			continue
		
		var mem_type:MemoryType = MemoryType.CURIOSITY # TODO: classify
		
		_record(mem_type, visual_component.sprite.position, current_tick, target_uid)
		updated_uids.append(target_uid)
	
	# Attempts to find the closest water position inside the vision triangle.
	var water_positions:Array[Vector2i] = []
	var x_lim:int = vision_triangle.a.x
	var y_range:Vector2i = Vector2i(minf(vision_triangle.b.y, vision_triangle.c.y), maxf(vision_triangle.b.y, vision_triangle.c.y))
	var x_n:int = mov.at.grid_position.x + REG.SCALE
	for y:int in range(y_range.x, y_range.y, REG.SCALE):
		for x:int in range(mov.at.grid_position.x, x_n, REG.SCALE):
			var posi:Vector2i = Vector2i(x, y).snappedi(REG.SCALE)
			if REG.TER_REG.get_biome(posi) == TerrainStore.BIOME.WATER:
				water_positions.append(posi)
				
		if not x_n > x_lim:
			x_n += REG.SCALE
		else:
			x_n -= REG.SCALE
	if not water_positions:
		return updated_uids

	var MIN_DIST:float = INF
	var closest_water_pos:Vector2i = water_positions.front()
	for point:Vector2i in water_positions:
		var dist:float = point.distance_to(mov.at.grid_position)
		if dist < MIN_DIST:
			closest_water_pos = point
			MIN_DIST = dist
	_record(MemoryType.WATER, closest_water_pos, current_tick)
	return updated_uids
## Builds the vision [Triangle2D] for this entity based on its [MovementComponent].
func _build_vision_triangle(mov:MovementComponent)->Triangle2D:
	var faces_right:bool = false
	if mov.faces_right:
		faces_right = mov.faces_right
	return Triangle2D.from_facing(
		mov.at.world_position,
		faces_right,
		VISION.range,
		VISION.width,
		VISION.back_offset)
func _record(type:MemoryType, position:Vector2, tick:int, uid:int = -1)->Dictionary:
	var result:Dictionary[String, MemoryEntry] = {
		'old': null,
		'new': null
	}
	var mem_slot:MemoryEntry = get_memory(type, uid)
	if mem_slot:
		result.old = mem_slot
		mem_slot.mem_id = uid
		mem_slot.type = type
		mem_slot.last_position = position
		mem_slot.last_tick = tick
		result.new = mem_slot
		return result
	if ENTRIES.size() >= _focus_limit:
		_forget_oldest(type)
	var new_entry:MemoryEntry = MemoryEntry.new()
	new_entry.mem_id = uid
	new_entry.type = type
	new_entry.last_position = position
	new_entry.last_tick = tick
	ENTRIES[type] = { uid: new_entry }
	result.new = ENTRIES[type][uid]
	return result
func _forget_oldest(type:MemoryType = MemoryType.CURIOSITY)->bool:
	if not _mem_tail: return false
	if type == MemoryType.CURIOSITY:
		var _forget:MemoryEntry = _mem_tail.values().pick_random()
		if ENTRIES[_forget.type].size() < 2: return false
		
		ENTRIES[_forget.type].erase(_forget.mem_id)
		return true
	var type_slot = get_all_related_memories(type)
	if not type_slot: return false
	
	var oldest_tick:int = INF
	var next_tail:MemoryEntry = type_slot.values()[0]
	var to_forget:MemoryEntry = type_slot.values()[0]
	for key in type_slot:
		if oldest_tick > type_slot[key].last_tick:
			oldest_tick = type_slot[key].last_tick
			next_tail = to_forget
			to_forget = type_slot[key]
	ENTRIES[type].erase(to_forget.mem_id)
	_mem_tail[type] = next_tail
	return true
## Attempts to get a specific memory. Will return null otherwise.
func get_memory(type:MemoryType, mid:int = -1)->MemoryEntry:
	if not ENTRIES.get(type): return null
	return ENTRIES[type].get(mid)
## Gets the whole class of memory by [param type].
func get_all_related_memories(type:MemoryType)->Dictionary[int, MemoryEntry]:
	return ENTRIES.get(type)
func get_closest_of(type:MemoryType)->MemoryEntry:
	var entries_of:Dictionary = get_all_related_memories(type)
	if not entries_of: return null
	
	var MIN:float = INF
	var found:MemoryEntry = entries_of[0]
	for mem_id:int in entries_of:
		var dist:float = entries_of[mem_id].last_position
		if dist < MIN:
			MIN = dist
			found = entries_of[mem_id]
	return found
func _to_string()->String:
	var message:String = str(flag) + ": " + get_script().get_global_name()
	for type:MemoryType in ENTRIES:
		for id:int in ENTRIES[type]:
			message += ":\n\t(%d) " % id + str(ENTRIES[type][id])
	return message
class MemoryEntry extends RefCounted:
	var mem_id:int = -1
	var type:MemoryType
	var last_position:Vector2 = -Vector2.ONE
	var last_tick:int = 0
	
	func _to_string()->String:
		if mem_id < 0:
			return "%s was last seen at " % MemoryType.keys()[type] + str(last_position) + "| t[%d]" % last_tick
		return "%d, a %s, was last seen at " % [mem_id, MemoryType.keys()[type]] + str(last_position) + "| t[%d]" % last_tick
		
