extends Resource
class_name Layer

var blend_mode : Blend_mode
var cells : Array[Base_cell]
var display

var display_name : String = ""
var layer_id : int
var size : Vector2

var visible : bool = true

var cell_factory

func _init(id : int, s : Vector2i, frames : int = 1, bm : Blend_mode = null, cf : Cell_factory = null):
	layer_id = id
	size = s
	
	if bm == null: blend_mode = Blend_mode.new()
	else: blend_mode = bm
	
	if cf == null: cell_factory = Cell_factory.new()
	else: cell_factory = cf
	
	for frame in range(frames):
		cells.append(cell_factory.get_cell(size, frame, frames))
	
	if cell_factory.replace_after_init:
		cell_factory = cell_factory.replace_after_init

func apply_to_image(image : Image, frame : int, delta : Tool.Tool_delta = null):
	if delta and !delta.should_update: return
	if visible:
		cells[frame].apply_to_texture(image, frame, blend_mode, delta)


func resize(resize_data : Med_image.Resize_data) -> void:
	for cell in cells:
		cell.resize(resize_data)
	size = resize_data.size


func duplicate_layer(new_id : int) -> Layer:
	return Layer.new(
		new_id, size, cells.size(), blend_mode, Cell_factory_copying.new(self)
	)
