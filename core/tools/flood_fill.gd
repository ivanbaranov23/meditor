extends Tool
class_name Flood_fill

var checked_pixels : Array[Vector2i] = []
var queue : Array[Vector2i] = []
var current_color
var _bm = Blend_mode.new()

func on_tool_started(pos : Vector2i, image : Med_image, mouse_input : InputManager.Mouse_input) -> Tool_delta:
	
	current_color = image.get_pixel_in_current(pos)
	queue.append(pos)
	while (!queue.is_empty()):
		var p = queue.pop_front()
		checked_pixels.append(p)
		draw_pixel(p, image, mouse_input)
		queue.append_array(get_neighbours(p, image))
	
	return Tool_delta.all_change()
func on_tool_ended(_pos : Vector2i, _image : Med_image, _mouse_input : InputManager.Mouse_input) -> Tool_delta:
	checked_pixels = []
	queue = []
	return Tool_delta.all_change()


func get_neighbours(pos : Vector2i, image : Med_image) -> Array[Vector2i]:
	var ans : Array[Vector2i] = []
	
	for x in range(-1, 2):
		for y in range(-1, 2):
			var neighbour = pos + Vector2i(x, y)
			if (
				image.check_pixel_inside(neighbour) and 
				compare_colors(image.get_pixel_in_current(neighbour), current_color) and 
				image.check_selection(neighbour)
				):
				if neighbour in checked_pixels: continue
				if neighbour in queue: continue
				ans.append(neighbour)
	
	return ans

func compare_colors(c1 : Color, c2 : Color):
	return c1 == c2


func draw_pixel(pos : Vector2i, image : Med_image, mouse_input : InputManager.Mouse_input):
	
	var ct = Controller.get_color(
		Controller.get_color_info_from_image(pos),
		mouse_input
	)
	var cb = image.get_pixel_in_current(pos)
	image.set_pixel_in_current(pos, _bm.blend(cb, ct), false)
