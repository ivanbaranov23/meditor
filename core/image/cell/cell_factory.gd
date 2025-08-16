extends Resource
class_name Cell_factory

var replace_after_init = null

func get_cell(size : Vector2i, _frame : int, _frames : int) -> Base_cell:
	return Image_cell.new(size.x, size.y)
