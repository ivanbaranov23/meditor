extends Panel


var image : Med_image :
	set(i):
		image = i
		if image:
			size = image.size
			image.selection_changed.connect(on_image_selection_changed)

func on_image_selection_changed() -> void:
	if image.pixel_selection:
		set_to_selection()
	else: 
		material.set_shader_parameter("selection_mask", Image.create_empty(1, 1, false, Image.FORMAT_RGBA8))
func set_to_selection() -> void:
	material.set_shader_parameter("selection_mask", image.pixel_selection.make_mask(image.size))
	material.set_shader_parameter("size", Vector2(image.size))
