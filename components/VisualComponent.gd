class_name VisualComponent
extends BaseComponent

enum SpriteType { DEBUG }
var type:SpriteType = SpriteType.DEBUG

var sprite:Node = null

func _init(_type:SpriteType = SpriteType.DEBUG, debug_color:Color = Color.PURPLE)->void:
	_set_flag()
	type = _type
	
	if type == SpriteType.DEBUG:
		_default(debug_color)

func _default(color:Color)->void:
	sprite = ColorRect.new()
	sprite.color = color
	sprite.name = "def_sprite_%5d" % randi()
	sprite.size = Vector2.ONE * REG.SCALE
	
	REG.ENT_LAYER.add_child(sprite)
