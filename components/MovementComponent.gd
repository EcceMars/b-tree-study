class_name MovementComponent
extends BaseComponent

## Movement type
enum TYPE {	OBSTACLE, AIR, AMPHIBIAM, GROUND, PHASE, WATER, EMPTY	}
var move_type:TYPE = TYPE.GROUND

## This component only operates if a [PositionComponent] is also registered
var at:PositionComponent = null
var path:Array[Vector2i] = []
var speed:float = 1.0
var has_target:bool = false
var faces_right:bool = true

func _init(uid:int)->void:
	at = REG.get_component(uid, REG.CFLAGS.POSITION)
	assert(at, "ERROR with entity (%d): an entity must ALWAYS have a PositionComponent to also have a MovementComponent!" % uid)
	_set_flag()

func _to_string()->String:
	var message:String = "\n" + str(flag) + ": " + get_script().get_global_name()
	message += "\n\tWorldPos: " + str(at.world_position) 
	message += "\n\tGridPos: " + str(at.grid_position)
	message += "\n\tPath: " + str(path) + "\t has target? " + str(has_target) + "\n"
	return message
	
