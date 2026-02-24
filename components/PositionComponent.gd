class_name PositionComponent
extends BaseComponent

## True, non-snapped position
var world_position:Vector2 = -Vector2.ONE
## Grid position (for collision and terrain checks)
var grid_position:Vector2i = -Vector2i.ONE
## If an entity should block the passage of others (usually for ground entities)
var solid:bool = false

func _init(ini_position:Vector2 = -Vector2.ONE)->void:
	_set_flag()
	world_position = REG.position_in_world(ini_position)
	grid_position = Vector2i(world_position).snappedi(REG.SCALE)
