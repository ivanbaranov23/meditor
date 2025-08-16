extends PopupMenu

@export var UI_layer : Layer

func _ready() -> void:
	
	Controller.configure_layer_rmb_menu(self)


func popup_at_mouse(layer_id : int):
	position = Vector2i.ZERO
	Controller.selectr_layer_in_current_image(layer_id)
	popup(Rect2i(Vector2i(get_mouse_position()), size))
