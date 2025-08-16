extends Resource
class_name Tool

var use_outside : bool = false
var respect_selection : bool = true

class Tool_delta:
	var changed_pixels : PackedVector2Array
	var full_cell = false
	var should_update = true
	var should_back = true
	
	static func from_pixel(pos : Vector2i) -> Tool_delta:
		var td = Tool_delta.new()
		td.changed_pixels.append(pos)
		return td
	
	static var _no_change : Tool_delta
	static func no_change() -> Tool_delta:
		if _no_change == null: 
			_no_change = Tool_delta.new()
			_no_change.should_update = false
		return _no_change
	
	static var _all_change : Tool_delta
	static func all_change() -> Tool_delta:
		if _all_change == null: 
			_all_change = Tool_delta.new()
			_all_change.should_update = true
			_all_change.full_cell = true
		return _all_change
	
	static var _no_backing : Tool_delta
	static func no_backing() -> Tool_delta:
		if _no_backing == null: 
			_no_backing = Tool_delta.new()
			_no_backing.should_back = false
		return _no_backing

func on_mouse_inside_pressed(_pos : Vector2i, _image : Med_image, _mouse_input : InputManager.Mouse_input) -> Tool_delta:
	return null
func on_tool_started(_pos : Vector2i, _image : Med_image, _mouse_input : InputManager.Mouse_input) -> Tool_delta:
	return null
func on_tool_ended(_pos : Vector2i, _image : Med_image, _mouse_input : InputManager.Mouse_input) -> Tool_delta:
	return null
