class_name BaseSystem
extends Object

static var TYPES:Dictionary[GDScript, String] = {
	ActionSystem: "ActionSystem",
	InputSystem: "InputSystem",
	MovementSystem: "MovementSystem",
	RenderSystem: "RenderSystem",
	StatusSystem: "StatusSystem"
	}

func update()->void: pass

func in_registry(script:GDScript = null)->String:
	if script:
		return TYPES.get(script)
	return TYPES.get(get_script())
