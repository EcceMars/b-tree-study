extends Node

const CFLAGS = BaseComponent.Flag
const NORMAL_UPDATE_LEN:float = 0.01

var MAX_ENTITIES:int = 1

var WIDTH:int = 32
var HEIGHT:int = 24
var SCALE:int = 16

## Next open unique id
var _open_uid:int = 0

var tick:int = 0
var DELTA:float = 0.0

## [Node2D] responsible for holding visuals
var ENT_LAYER:Node2D = null
var TERRAIN_LAYER:Node2D = null

## Unique id to list of [BaseComponent] bitmask signature
var ENTITIES:Dictionary[int, int] = {}
## [BaseComponent] registry by unique id: uid -> { [enum BaseComponent.Flag]: [BaseComponent] }.
## Use [method get_component] to access.
var COMPONENT_STORE:Dictionary[int, Dictionary] = {}

var SYSTEMS:Dictionary[String, BaseSystem] = {}

## [ActionSystem]
var ACT:ActionSystem = null
var TER_REG:TerrainRegistry = null

var DATA:DataStore = null

func start(MAIN:Node, max_entities:int = MAX_ENTITIES, width:int = WIDTH, height:int = HEIGHT)->void:
	process_mode = Node.PROCESS_MODE_DISABLED
	
	MAX_ENTITIES = max_entities
	WIDTH = width
	HEIGHT = height
	
	ENT_LAYER = Node2D.new()
	ENT_LAYER.name = "ENTITIES"
	ENT_LAYER.y_sort_enabled = true
	
	MAIN.add_child(ENT_LAYER)
	
	TERRAIN_LAYER = Node2D.new()
	TERRAIN_LAYER.name = "TERRAIN"
	TERRAIN_LAYER.z_index = -10
	
	MAIN.add_child(TERRAIN_LAYER)
	
	ACT = ActionSystem.new()
	DATA = DataStore.new()
	TER_REG = TerrainRegistry.new()
## Update all systems at [SYSTEMS].
func update()->void:
	for system:BaseSystem in SYSTEMS.values(): system.update()
	tick += 1
## Starts [param system] and adds it to the [SYSTEMS].
func start_system(system:BaseSystem)->void:
	SYSTEMS[system.in_registry()] = system
func get_system(system:GDScript)->BaseSystem:
	return SYSTEMS.get(system.get_global_name())
## Register a new entity.
## Returns -1 if registry is full.
func create_entity()->int:
	var uid:int = _request_uid()
	ENTITIES[uid] = 0
	COMPONENT_STORE[uid] = {}
	return uid
## Destroys an entity and removes all its components.
## Uses swap-and-pop pattern for O(1) removal.
func destroy_entity(uid:int)->void:
	if not _is_valid_entity(uid): return

	var last_uid:int = _open_uid - 1
	if uid != last_uid:
		ENTITIES[uid] = ENTITIES[last_uid]
		COMPONENT_STORE[uid] = COMPONENT_STORE[last_uid]
	ENTITIES.erase(last_uid)
	COMPONENT_STORE.erase(last_uid)
	_open_uid -= 1
## Register [param component] to uid.
func add_component(uid:int, component:BaseComponent, override:bool = false)->BaseComponent:
	if not _is_valid_entity(uid): return null
	if not component or not component.flag: return null
	
	ENTITIES[uid] |= component.flag
	if not override and COMPONENT_STORE[uid].get(component.flag): return COMPONENT_STORE[uid][component.flag]
	COMPONENT_STORE[uid][component.flag] = component
	return COMPONENT_STORE[uid][component.flag]
## Undoes the entity|component register and deletes the component
func delete_component(uid:int, flag:int)->void:
	if not COMPONENT_STORE[uid].get(flag): return
	
	ENTITIES[uid] &= ~flag
	COMPONENT_STORE[uid].erase(flag)
## Gets all components for an entity.
func get_entity_components(uid:int)->Dictionary:
	if not _is_valid_entity(uid): return {}
	return COMPONENT_STORE[uid]
## Query all entities using a bitmask
func get_entities_by(bitmask:int)->Array[int]:
	var result:Array[int] = []
	for uid:int in _open_uid:
		if has_components(uid, bitmask):
			result.append(uid)
	return result
func get_component(uid:int, flag:int)->BaseComponent:
	if not _is_valid_entity(uid): return null
	return COMPONENT_STORE[uid].get(flag)
## For a more complete search use: BEHAVIOR | MOVEMENT (when checking for a list of components)
func has_components(uid:int, required_mask:int)->bool:
	if not _is_valid_entity(uid):
		return false
	return (ENTITIES[uid] & required_mask) == required_mask
## A check if entity ID is valid (0 : _open_uid).
func _is_valid_entity(uid:int)->bool:
	return uid in range(0, _open_uid) and ENTITIES.has(uid)
## Registers an unused unique id and returns it.
func _request_uid()->int:
	if _open_uid >= MAX_ENTITIES: return -1
	var uid:int = _open_uid
	_open_uid += 1
	return uid
func position_in_world(position:Vector2 = -Vector2.ONE)->Vector2:
	if position != -Vector2.ONE:
		return position.clamp(Vector2.ZERO, Vector2(WIDTH, HEIGHT) * SCALE)
	return Vector2(
		randi() % WIDTH,
		randi() % HEIGHT
	) * SCALE
