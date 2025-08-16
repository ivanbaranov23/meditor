extends MarginContainer

@onready var header: HBoxContainer = $H/header
@onready var arrow: TextureButton = $H/header/arrow

@onready var edit: Label = $H/header/edit

var layer : Layer
var layer_id : int = 0
signal layer_button_pressed
signal on_layer_moved
signal on_visibility_toggled

signal right_clicked

var is_dragging = false
var drag_delay : float = 0.0

func _ready() -> void:
	if layer and (layer.display_name != ""):
		edit.text = layer.display_name
	else:
		edit.text = "layer " + str(layer_id + 1)

func _move_gui_input(event: InputEvent) -> void:
	if event is InputEventAction and event.action == "drag":
		is_dragging = event.pressed

func _set_dragging(dr : bool) -> void:
	is_dragging = dr
	if is_dragging:
		modulate = Color.GRAY
	else:
		modulate = Color.WHITE

func _process(delta: float) -> void:
	drag_delay += delta
	if is_dragging and (drag_delay > 0.1):
		if get_local_mouse_position().y < 0.0:
			#move up
			drag_delay = 0.0
			on_layer_moved.emit(layer_id, 1)
		elif get_local_mouse_position().y > custom_minimum_size.y:
			#move down
			drag_delay = 0.0
			on_layer_moved.emit(layer_id, -1)


func on_current_layer_changed(new_l, _old_l):
	arrow.button_pressed = false
	if new_l == layer_id:
		arrow.button_pressed = true

func _set_header_width(w):
	header.custom_minimum_size.x = w


func _on_arrow_pressed() -> void:
	layer_button_pressed.emit(layer_id)


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			get_tree().get_first_node_in_group("layer_rmb").popup_at_mouse(layer_id)


func _on_visible_toggled(toggled_on: bool) -> void:
	layer.visible = !toggled_on
	on_visibility_toggled.emit(layer_id, !toggled_on)
