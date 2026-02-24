class_name BaseComponent
extends RefCounted

var flag:Flag = Flag.NONE
## Bitmask table for components
enum Flag {
	NONE = 0,
	
	BEHAV_TREE	= 1 << 0,		## Structure for general behavior
	MEMORY		= 1 << 1,
	MOVEMENT		= 1 << 2,		## For moving an entity around
	POSITION		= 1 << 3,		## Holds a position in the world
	STATUS		= 1 << 4,		## Vital and ID data
	VISUAL		= 1 << 5,		## Holds the sprite data
	
	}

var _registry:Dictionary[GDScript, Flag] = {
	BehaviorTreeComponent:	Flag.BEHAV_TREE,
	MemoryComponent:			Flag.MEMORY,
	MovementComponent:		Flag.MOVEMENT,
	PositionComponent:		Flag.POSITION,
	StatusComponent:			Flag.STATUS,
	VisualComponent:			Flag.VISUAL
	}

func _set_flag()->bool:
	if not _registry.get(get_script()): return false
	flag = _registry.get(get_script())
	return true

func _to_string()->String:
	return get_script().get_global_name()
