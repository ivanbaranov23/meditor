extends Layer_factory
class_name Layer_factory_from_image

var my_im

func _init(im : Image):
	my_im = im

func get_layer(num : int, size : Vector2i, param : Dictionary = {}): 
	pass
