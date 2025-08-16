extends Resource
class_name Layer_factory

func get_layer(num : int, size : Vector2i, param : Dictionary = {}): 
	var bm = null
	var cf = null
	var frames = 1
	if param:
		bm = param.get("blend_mode", null)
		cf = param.get("cell_factory", null)
		frames = param.get("frames", 1)
	var layer = Layer.new(num, size, frames, bm, cf)
	return layer
