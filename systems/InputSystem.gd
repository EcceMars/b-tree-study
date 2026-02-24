## Handles player input for actor-controlled entities.
class_name InputSystem
extends BaseSystem

const MOVE_THRESHOLD:float = 0.08
var button_delta:float = 0.0

func update()->void:
	for uid:int in REG.get_entities_by(REG.CFLAGS.MOVEMENT):
		if Input.is_action_just_released("look"):
			REG.ACT.look_forward(uid)
			print(REG.get_entity_components(uid))
		
		var input_dir:Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		
		if input_dir != Vector2.ZERO:
			button_delta = clampf(button_delta + REG.DELTA, 0.0, MOVE_THRESHOLD)
			if button_delta >= MOVE_THRESHOLD:
				REG.ACT.move_to(uid, input_dir * REG.SCALE, true)
		else:
			button_delta = 0.0
