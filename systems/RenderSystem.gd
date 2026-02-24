class_name RenderSystem
extends BaseSystem

func update()->void:
	_update_positions()
func _update_positions()->void:
	for uid:int in REG.get_entities_by(REG.CFLAGS.VISUAL):
		var visual_component:VisualComponent = REG.get_component(uid, REG.CFLAGS.VISUAL)
		if not visual_component or not visual_component.sprite: continue
		
		var position:PositionComponent = REG.get_component(uid, REG.CFLAGS.POSITION)
		if not position: continue
		
		visual_component.sprite.position = position.world_position
		
		var movement_component:MovementComponent = REG.get_component(uid, REG.CFLAGS.MOVEMENT)
		if visual_component.sprite is ColorRect or not movement_component: continue
		
		visual_component.sprite.flip_h = not movement_component.faces_right
