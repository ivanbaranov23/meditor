extends Tool
class_name Rect_selector

var pos1 : Vector2i
var pos2 : Vector2i


func on_tool_started(pos : Vector2i, image : Med_image, mouse_input : InputManager.Mouse_input) -> Tool_delta:
	print("[rect selector] starting")
	pos1 = pos
	if (image.pixel_selection == null):
		image.pixel_selection = Selection_pixel.new()
		image.pixel_selection.size = image.size
	if mouse_input.left and mouse_input.double:
		image.pixel_selection = null
		image.trigger_selection_change()
	return Tool_delta.no_backing()
func on_mouse_inside_pressed(_pos : Vector2i, _image : Med_image, _mouse_input : InputManager.Mouse_input) -> Tool_delta:
	return Tool_delta.no_backing()
func on_tool_ended(pos : Vector2i, image : Med_image, mouse_input : InputManager.Mouse_input) -> Tool_delta:
	print("[rect selector] ending")
	pos2 = pos
	if (image.pixel_selection is Selection_pixel):
		if mouse_input.left:
			image.pixel_selection.add_from_rect(pos1, pos2)
		else:
			image.pixel_selection.subtract_from_rect(pos1, pos2)
		image.trigger_selection_change()
		
	return Tool_delta.no_backing()
