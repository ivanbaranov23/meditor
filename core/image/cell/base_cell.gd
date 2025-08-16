extends Resource
class_name Base_cell



func duplicate_cell() -> Base_cell:
	return self.duplicate(true)

func get_size() -> Vector2i:
	return Vector2i.ONE
func check_inside(pos : Vector2i) -> bool:
	var s = get_size()
	return 0 <= pos.x and 0 <= pos.y and pos.x < s.x and pos.y < s.y

func set_pixelv(_pos : Vector2i, _color : Color) -> void:
	pass
func get_pixelv(_pos : Vector2i) -> Color:
	return Color.BLACK

func resize(_resize_data : Med_image.Resize_data) -> void:
	pass

func apply_to_texture(im : Image, offset : int, blend_mode : Blend_mode, delta : Tool.Tool_delta = null):
	#if delta == null: return
	
	if (delta == null) or delta.full_cell:
		var size = get_size()
		for x in size.x:
			for y in size.y:
				var pos = Vector2i(x + offset, y)
				var color = blend_mode.blend(im.get_pixelv(pos), get_pixelv(pos))
				im.set_pixelv(pos, color)
	else:
		for pos in delta.changed_pixels:
			if !check_inside(pos): continue
			var color = blend_mode.blend(im.get_pixelv(pos), get_pixelv(pos))
			im.set_pixelv(pos, color)
