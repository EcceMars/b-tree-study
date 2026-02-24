extends Node

const MAX_ENTITIES:int = 240
const WIDTH:int = 320
const HEIGHT:int = 240
const SCALE:int = 16

func _ready()->void:
	REG.start(self, MAX_ENTITIES, WIDTH, HEIGHT)
	
	REG.start_system(InputSystem.new())
	REG.start_system(MovementSystem.new())
	REG.start_system(RenderSystem.new())
	REG.start_system(StatusSystem.new())
	
	REG.get_entity_components(_spawn_any())
	
	print(REG.get_entity_components(0))

func _spawn_any()->int:
	var uid:int = REG.create_entity()
	REG.add_component(uid, BehaviorTreeComponent.new())
	var position:PositionComponent = REG.add_component(uid, PositionComponent.new())
	REG.add_component(uid, MemoryComponent.new(position.grid_position))
	REG.add_component(uid, MovementComponent.new(uid))
	REG.add_component(uid, StatusComponent.new("Hero", "Male"))
	REG.add_component(uid, VisualComponent.new())
	
	return uid

func _process(delta:float)->void:
	REG.DELTA = delta
	REG.update()
