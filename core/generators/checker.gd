extends Node2D


func _ready() -> void:
	var image = Image.create_empty(256, 2, true, Image.FORMAT_RGBA8)
	
	for x in range(256):
		
		image.set_pixel(x, 0, Color.from_hsv(1.0, 0.3, 1.0))
		image.set_pixel(x, 1, Color.from_hsv(1.0, 0.6, 1.0))
	
	image.save_png("UI/checker.png")
