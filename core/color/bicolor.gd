extends Color_selector
class_name Bicolor

var c1 : Color
var c2 : Color

func get_color(_ci : Color_info, mi : InputManager.Mouse_input) -> Color:
	if mi.left: return c1
	return c2
