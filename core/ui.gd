extends CanvasLayer

#var image : Med_image
func get_image() -> Med_image:
	return Controller.get_current_image()

@onready var names: VBoxContainer = $V/V/lower/cont/HS/names
@onready var frames: VBoxContainer = $V/V/lower/cont/HS/frames

@export var Layer_scene : PackedScene
@export var Cell_scene : PackedScene

func _ready() -> void:
	set_to_current_image.call_deferred()
	Controller.current_image_changed.connect(set_to_current_image)

func _add_layer_displpay(l : int = -1, id : int = -1):
	var layer = Layer_scene.instantiate()
	var image = get_image()
	
	layer.layer_id = id
	layer.layer = image.layers[id]
	image.current_layer_changed.connect(layer.on_current_layer_changed)
	layer.layer_button_pressed.connect(image.select_layer)
	layer.on_visibility_toggled.connect(image.set_layer_visible)
	
	if names.get_child_count() == 0 or (l == -1): 
		names.add_child(layer)
		names.move_child(layer, 0)
	else: 
		names.add_child(layer)
		names.move_child(layer, _layer_id(l))
	layer.on_current_layer_changed(image.current_layer, 0)
	
	layer.on_layer_moved.connect(image.move_layer)
func _delete_all_layers():
	for ch in names.get_children():
		names.remove_child(ch)
		ch.queue_free()

func reorder_layers(redo : bool = false):
	if redo:
		_delete_all_layers()
	
	var layer_id_layer = {}
	var image = get_image()
	for child in names.get_children():
		layer_id_layer[child.layer_id] = child
	
	for i in range(image.layers.size()):
		if image.layers[_layer_id(i)].layer_id in layer_id_layer:
			names.move_child(layer_id_layer[image.layers[_layer_id(i)].layer_id], i)
			layer_id_layer.erase(image.layers[_layer_id(i)].layer_id)
		else:
			_add_layer_displpay(_layer_id(i), image.layers[_layer_id(i)].layer_id)
	
	for left_over_layer in layer_id_layer.values():
		names.remove_child(left_over_layer)
	
	
func _layer_id(id : int) -> int:
	return get_image().layers.size() - id - 1

func _physics_process(_delta: float) -> void:
	_update_bottom_label()

@onready var bottom_label: Label = $V/bottom_label
func _update_bottom_label():
	var txt : String = ""
	if Controller.get_current_image() == null:
		txt += "Mouse Position: " + str(InputManager.get_mouse_posi().x) + " " + str(InputManager.get_mouse_posi().y)
	else:
		var image = Controller.get_current_image()
		var pos = image.to_local_pixel_pos(InputManager.get_mouse_pos())
		txt += "Mouse Position: " + str(pos.x) + " " + str(pos.y)
	
	bottom_label.text = txt


func _on_color_color_changed(color: Color) -> void:
	Controller.set_color(color)



func set_to_current_image():
	if get_image() == null: return
	_delete_all_layers()
	
	var image = get_image()
	if !(image.layers_updated.is_connected(reorder_layers)):
		image.layers_updated.connect(reorder_layers)
	
	for l in range(image.layers.size()):
		_add_layer_displpay(l, image.layers[l].layer_id)
