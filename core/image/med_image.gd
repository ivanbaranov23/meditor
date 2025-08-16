extends Resource
class_name Med_image

var name : String = ""
var holders : Array = []
var current_holder = 0

var layers : Array[Layer] = []
var frame_number : int = 1
var current_frame : int = 0

var current_layer = 0
var base_layer : Layer
signal current_layer_changed

var size : Vector2i = Vector2i.ONE * 16
signal size_changed

var current_cell_selection : Vector2i = Vector2.ZERO
var locked : bool = false

var pixel_selection : Selection_pixel
signal selection_changed

var undoer : Undoer

signal cell_updated
signal layer_updated
signal layers_updated
signal frame_updated
signal frames_updated
signal image_updated

func _init(n : String, w : int, h : int, param : Dictionary):
	size = Vector2i(w, h)
	
	if param:
		if param.get("layer_factory", false):
			add_layer(-1, param.layer_factory, param)
		elif param.get("add_layer", true):
			add_layer(-1, null, param)
	else:
		add_layer(-1, null, param)
	name = n
	
	undoer = Undoer.new(self)

#holders
func add_holder(h) -> void:
	h.view_id = holders.size()
	holders.append(h)
	current_holder = holders.size() - 1
func get_mouse_inside() -> bool:
	for h in holders:
		if h.mouse_inside(): return true
	return false
func get_current_holder() -> Node2D:
	return holders[current_holder]

#utils
func check_pixel_inside(pos : Vector2i) -> bool:
	return (
		(pos.x >= 0) and (pos.y >= 0) and (pos.x < size.x) and (pos.y < size.y) 
	)
func to_local_pixel_pos(pos : Vector2) -> Vector2i:
	if !holders.is_empty():
		return Vector2i(holders[current_holder].to_local(pos))
	return Vector2i(pos)
func to_global_pixel_pos(pos : Vector2) -> Vector2:
	if !holders.is_empty():
		return Vector2i(holders[current_holder].to_global(pos))
	return Vector2(pos)

#select
func unselect():
	for h in holders:
		h.z_index = 0
func select(holder_id : int = -1):
	if holder_id == -1:
		holders[current_holder].z_index = 10
	else:
		holders[holder_id].z_index = 10

#drawing
func set_pixel_in_current(pos : Vector2i, color : Color, check_for_updates : bool = true) -> void:
	if !check_pixel_inside(pos): return
	var c = get_current_cell().get_pixelv(pos)
	
	
	#var cell : Base_cell = get_current_cell().duplicate() as Base_cell
	layers[current_layer].cells[current_frame].set_pixelv(pos, color)
	if check_for_updates and (c != color):
		update_current()
		#undoer.add_change(Cell_change.from_cells(current_layer, current_frame, cell, get_current_cell()))
func get_pixel_in_current(pos : Vector2) -> Color:
	if !check_pixel_inside(pos): return Color.TRANSPARENT
	return layers[current_layer].cells[current_frame].get_pixelv(pos)

#size
class Resize_data:
	var size : Vector2i
	var left : int
	var top : int
	var canvas_only : bool
func resize(resize_data : Resize_data) -> void:
	if size == resize_data.size: return
	
	#redo all cells
	if base_layer: base_layer.resize(resize_data)
	for l in layers:
		l.resize(resize_data)
	size = resize_data.size
	force_update = true
	size_changed.emit()
	update_current()


#cell
func set_cell(layer : int, frame : int, cell : Base_cell, log_to_undoer : bool = false) -> void:
	if log_to_undoer:
		undoer.add_change(Cell_change.from_cells(layer, frame, get_cell(layer, frame), cell))
	layers[layer].cells[frame] = cell
func set_current_cell(cell : Base_cell, log_to_undoer : bool = false) -> void:
	set_cell(current_layer, current_frame, cell, log_to_undoer)

func get_cell(layer : int, frame : int) -> Base_cell:
	return layers[layer].cells[frame]
func get_current_cell() -> Base_cell:
	return layers[current_layer].cells[current_frame]

var last_change : Tool.Tool_delta
func update_current(delta : Tool.Tool_delta = null):
	last_change = delta
	frame_updated.emit(current_frame)
	layer_updated.emit(current_layer)
#func on_mouse_press(pos, last_mouse_pos):
	#var color = Controller.get_color(true)
	##return
	#if last_mouse_pos == null:
		#layers[current_layer].cells[0].set_pixelv(Vector2i(pos), color)
	#else:
		#var Ll : float = (pos - last_mouse_pos).length() + 1
		#for L in range(0, Ll):
			#layers[current_layer].cells[0].set_pixelv(pos * L / Ll + last_mouse_pos * (1.0 - L / Ll), color)
	#
	##update_layers()
	#cell_updated.emit(current_cell_selection.y)
	#frame_updated.emit(0)
	#image_updated.emit()

var last_image : Image
var force_update : bool = false
func get_frame_as_image(frame : int) -> Image:
	var image : Image
	
	if !force_update and (last_image and last_change and !last_change.full_cell): 
		image = last_image
		if base_layer:
			base_layer.apply_to_image(image, frame, last_change)
		for layer in layers:
			layer.apply_to_image(image, frame, last_change)
		
	else: 
		image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
		if base_layer:
			base_layer.apply_to_image(image, frame, last_change)
		for layer in layers:
			layer.apply_to_image(image, frame, last_change)
		
		force_update = false
	
	
	last_image = image
	return image

#layers
func add_layer(n : int = -1, layer_factory : Layer_factory = null, param : Dictionary = {}) -> void:
	
	if layer_factory == null: layer_factory = Layer_factory.new()
	
	var layer : Layer = layer_factory.get_layer(layers.size(), size, param)
	if n == -1:
		layers.append(layer)
		select_layer(0)
	else: 
		layers.insert(n, layer)
		select_layer(n)
	
	layer_updated.emit(current_layer, layer.layer_id)
	layers_updated.emit()
	frame_updated.emit(current_frame)
	image_updated.emit()
func add_layer_l(n : int = -1, layer : Layer = null) -> void:
	if n == -1:
		layers.append(layer)
	else: 
		layers.insert(n, layer)
	
	#layer_updated.emit(current_layer, layer.layer_id)
	layers_updated.emit()
	frame_updated.emit(current_frame)
	image_updated.emit()

func duplicate_layer(n : int = -1):
	if n == -1: n = current_layer
	
	add_layer_l(n, layers[current_layer].duplicate_layer(layers.size()))
	re_id_layers()

func set_layer_visible(l : int, vis : bool) -> void:
	get_layer_from_id(l).visible = vis
	force_update = true
	last_change = null
	frame_updated.emit(current_frame)
func select_layer(l : int) -> void:
	#if l == current_layer: return
	current_layer_changed.emit(l, current_layer)
	current_layer = l

func get_layer_from_id(id : int) -> Layer:
	for l in layers:
		if l.layer_id == id:
			return l
	return null

func move_layer(id : int, delta : int) -> void:
	var layer = get_layer_from_id(id)
	var cur_index = layers.find(layer)
	if (cur_index + delta < 0) or (cur_index + delta >= layers.size()): 
		return
	
	var l = layers.pop_at(cur_index)
	layers.insert(cur_index + delta, l)
	
	layers_updated.emit()
	frame_updated.emit(current_frame)
	image_updated.emit()
	
	update_current()
func remove_layer(id : int) -> void:
	if current_layer == id: current_layer = 0
	layers.pop_at(id)
	re_id_layers()
	force_update = true
	last_change = null
	frame_updated.emit(current_frame)

func re_id_layers() -> void:
	for l_id in range(layers.size()):
		layers[l_id].layer_id = l_id
	layers_updated.emit(true)
#selection
func trigger_selection_change() -> void:
	selection_changed.emit()
func check_selection(pos : Vector2i) -> bool:
	if pixel_selection:
		return pixel_selection.check_inside(pos)
	return true

#undo redo
func back_current_cell(prev_cell : Base_cell):
	print("[med image ", name, "] backing image")
	undoer.add_change(Cell_change.from_cells(current_layer, current_frame, prev_cell, get_current_cell()))

func undo():
	undoer.undo()
	update_current()
func redo():
	undoer.redo()
	update_current()
