class_name Simple_2color

var color1 : Color = Color.BLACK
var color2 : Color = Color.TRANSPARENT

func set_color(color : Color) -> void:
	color1 = color
func get_color(mouse_left_click : bool, _param = null) -> Color:
	return color1 if mouse_left_click else color2
