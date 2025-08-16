extends Node2D

func _ready() -> void:
	var image = Image.create_empty(256, 1, true, Image.FORMAT_RGBA8)
	
	for x in range(256):
		
		
		image.set_pixel(x, 0, Color.from_hsv(x / 255.0, 1.0, 1.0))
	
	image.save_png("UI/hue_strip.png")
