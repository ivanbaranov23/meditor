extends Resource
class_name Color_selector

class Color_info:
	var pos : Vector2i = Vector2i.ONE * -1
	var base_color : Color = Color.TRANSPARENT
	
	static func from(p : Vector2i, c : Color) -> Color_info:
		var ci = Color_info.new()
		ci.pos = p
		ci.base_color = c
		return ci

func get_color(_ci : Color_info, _mi : InputManager.Mouse_input) -> Color:
	return Color.WHITE
