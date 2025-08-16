

#var frame_number : int = 1

func image_to_file(image : Med_image):
	var metadata = {
		"name": image.name,
		"size": vec_to_file(image.size)
	}
	
	metadata["layers"] = {
		"base": layer_to_file(image.base_layer),
		"layers": []
	}
	for l in image.layers:
		metadata.layers.layers.append(layer_to_file(l))
	
	
	var file = {
		"version": 1,
		"metadata": metadata
	}
	
	return file
func file_to_image(file : Dictionary) -> Med_image:
	assert(file["version"] == 1)
	var metadata = file.metadata
	var size = file_to_vec(metadata.size)
	
	var image : Med_image = Med_image.new(metadata.name, size.x, size.y, {
		"add_layer": false
	})
	
	if metadata.layers.get("base"):
		image.base_layer = file_to_layer(metadata.layers.base, size)
	for l in metadata.layers.get("layers", []):
		var layer : Layer = file_to_layer(l, size)
		image.add_layer_l(layer.layer_id, layer)
	
	return image



var cells : Array[Base_cell]
var display

var layer_id : int
#layers
func layer_to_file(layer : Layer):
	if layer == null: return {}
	var layer_file = {
		"id": layer.layer_id,
		"blend_mode": blend_mode_to_file(layer.blend_mode),
		"cells": []
	}
	for cell in layer.cells:
		layer_file.cells.append(cell_to_file(cell))
	return layer_file
func file_to_layer(file : Dictionary, size : Vector2i) -> Layer:
	var layer = Layer.new(file.id, size, 0)
	#blend_mode
	#cell factory
	for c in file.cells:
		layer.cells.append(file_to_cell(c))
	return layer

#cells
func cell_to_file(cell : Base_cell):
	if cell is Image_cell:
		var cell_file = {
			"type": "image",
			"image": cell.get_image().save_png_to_buffer()
		}
		
		return cell_file
	
	return {"type": "error"}
func file_to_cell(file : Dictionary) -> Base_cell:
	if file.type == "image":
		var im = Image.new()
		im.load_png_from_buffer(file.image)
		var cell = Image_cell.new(1, 1, im)
		
		return cell
	
	return null

#blend mode
func blend_mode_to_file(_bm : Blend_mode):
	return ":P"

#utils
func vec_to_file(vec : Vector2i):
	return [vec.x, vec.y]
func file_to_vec(f):
	return Vector2i(f[0], f[1])
