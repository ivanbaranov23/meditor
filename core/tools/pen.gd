extends Tool
class_name Pen

var last_pos : Vector2i = Vector2i.ONE * -1
var stopped : bool = false

var _bm = Blend_mode.new()

var _pixel_changed : Array[Vector2i] = []

func on_mouse_inside_pressed(pos : Vector2i, image : Med_image, mouse_input : InputManager.Mouse_input) -> Tool_delta:
	if stopped: return Tool_delta.no_change()
	if pos == last_pos:
		draw_pixel(pos, image, mouse_input)
		return Tool_delta.from_pixel(pos)
	else:
		var tool_delta = draw_line(pos, last_pos, image, mouse_input)
		last_pos = pos
		return tool_delta
func on_tool_started(pos : Vector2i, image : Med_image, mouse_input : InputManager.Mouse_input) -> Tool_delta:
	print("[pen] started")
	if Input.is_action_pressed("shift"):
		print("[pen] drawing line from previous point")
		stopped = true
		return draw_line(pos, last_pos, image, mouse_input)
	else:
		print("[pen] starting from new point")
		last_pos = pos
	return Tool_delta.no_change()
func on_tool_ended(pos : Vector2i, _image : Med_image, _mouse_input : InputManager.Mouse_input) -> Tool_delta:
	print("[pen] ended")
	last_pos = pos
	stopped = false
	_pixel_changed.clear()
	return Tool_delta.no_change()


func draw_pixel(pos : Vector2i, image : Med_image, mouse_input : InputManager.Mouse_input, update : bool = true):
	if pos in _pixel_changed: return
	if !image.check_selection(pos): return
	_pixel_changed.append(pos)
	
	var ct = Controller.get_color(
		Controller.get_color_info_from_image(pos),
		mouse_input
	)
	var cb = image.get_pixel_in_current(pos)
	image.set_pixel_in_current(pos, _bm.blend(cb, ct), update)
	
func draw_line(pos1 : Vector2i, pos2 : Vector2i, image : Med_image, mouse_input : InputManager.Mouse_input) -> Tool.Tool_delta:
	var delta: Vector2 = (pos2 - pos1)
	var step : float
	if (abs(delta.x) > abs(delta.y)): step = abs(delta.x)
	else: step = abs(delta.y)
	
	delta /= step
	var tool_delta = Tool.Tool_delta.new()
	
	for i in range(0, step):
		draw_pixel(pos1 + Vector2i(delta * i), image, mouse_input, false)
		tool_delta.changed_pixels.append(pos1 + Vector2i(delta * i))
	return tool_delta
	
