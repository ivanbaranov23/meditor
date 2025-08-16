extends Selection
class_name Selection_pixel

signal pixels_changed

var pixels : Array[Vector2i] = []
var size : Vector2i = Vector2i.ONE

func check_inside(pos : Vector2i, _param : Dictionary = {}) -> bool:
	return pos in pixels

func erase() -> void:
	pixels.clear()
func add_from_rect(start : Vector2i, end : Vector2i) -> void:
	for x in range(min(start.x, end.x), max(start.x, end.x) + 1):
		for y in range(min(start.y, end.y), max(start.y, end.y) + 1): 
			add(Vector2i(x,y))
func subtract_from_rect(start : Vector2i, end : Vector2i):
	for x in range(min(start.x, end.x), max(start.x, end.x) + 1):
		for y in range(min(start.y, end.y), max(start.y, end.y) + 1): 
			if Vector2i(x,y) in pixels:
				pixels.erase(Vector2i(x,y))

func add(v : Vector2i) -> void:
	if !(v in pixels): 
		if v.x >= 0 and v.x < size.x and v.y >= 0 and v.y < size.y:
			pixels.append(v)

func make_mask(size : Vector2i) -> ImageTexture:
	var image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	
	for p in pixels:
		image.set_pixelv(p, Color.WHITE)
	
	return ImageTexture.create_from_image(image)
