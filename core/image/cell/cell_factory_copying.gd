extends Cell_factory
class_name Cell_factory_copying

var layer_from : Layer

func _init(l : Layer):
	layer_from = l
	replace_after_init = l.cell_factory

func get_cell(_size : Vector2i, frame : int, _frames : int) -> Base_cell:
	return layer_from.cells[frame].duplicate_cell()
