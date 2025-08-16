extends Camera2D

var zoom_int : int = 0


func _ready() -> void:
	#zoom_int = 10
	zoom = Vector2.ONE * _get_zoom_float()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("zoomIn"):
		#
		var last_zoom : float = _get_zoom_float()
		zoom_int += 1
		var new_zoom : float = _get_zoom_float()
		
		_set_new_zoom(last_zoom, new_zoom)
	if event.is_action_pressed("zoomOut"):
		#
		var last_zoom : float = _get_zoom_float()
		zoom_int -= 1
		var new_zoom : float = _get_zoom_float()
		
		_set_new_zoom(last_zoom, new_zoom)

func _get_zoom_float() -> float:
	if zoom_int >= 0:
		return zoom_int + 1
	
	return 1.0 / abs(zoom_int)
func _set_new_zoom(last_zoom : float, new_zoom : float):
	var local_mouse_pos = get_local_mouse_position() * last_zoom
	position = get_global_mouse_position() - local_mouse_pos / new_zoom
	zoom = Vector2.ONE * new_zoom
