extends Cell_factory
class_name Cell_factory_from_image

var my_im

func _init(im : Image):
	my_im = im
	replace_after_init = Cell_factory.new()

func get_cell(_size : Vector2i, _frame : int, _frames : int) -> Base_cell:
	return Image_cell.new(0, 0, my_im)
