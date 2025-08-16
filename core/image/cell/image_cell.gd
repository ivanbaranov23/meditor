extends Base_cell
class_name Image_cell

var _image : Image


func _init(w : int = 1, h : int = 1, im : Image = null):
	if im:
		_image = im
	else:
		_image = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
func duplicate_cell() -> Base_cell:
	return Image_cell.new(1, 1, self._image.duplicate())

func get_image() -> Image:
	return _image

func get_size() -> Vector2i:
	return _image.get_size()


func set_pixelv(pos : Vector2i, color : Color) -> void:
	if check_inside(pos):
		_image.set_pixelv(pos, color)
func get_pixelv(pos : Vector2i) -> Color:
	if check_inside(pos):
		return _image.get_pixelv(pos)
	return Color.TRANSPARENT


func resize(resize_data : Med_image.Resize_data) -> void:
	var new_image = Image.create_empty(resize_data.size.x, resize_data.size.y, false, Image.FORMAT_RGBA8)
	
	for x in range(resize_data.size.x):
		for y in range(resize_data.size.y):
			var pos_old = Vector2i(x - resize_data.left, y - resize_data.top)
			new_image.set_pixel(x, y, get_pixelv(pos_old))
	
	_image = new_image
