extends Resource
class_name Undoer

var image : Med_image
var changes : Array[Undoable_change] = []
var current_change : int = 0

var _last_action = ""

func _init(im : Med_image):
	image = im
	add_image_change()


func add_change(change : Undoable_change):
	changes.resize(current_change)
	
	changes.push_back(change)
	current_change += 1

func add_image_change():
	var ch = Cell_change.new()
	for l in range(image.layers.size()):
		for f in range(image.frame_number):
			ch.changed_cells[Vector2i(l, f)] = [null, image.get_cell(l, f).duplicate_cell()]
			
	add_change(ch)

func undo():
	print(current_change, " ", changes.size())
	if current_change == 1: return
	current_change -= 1
	changes[current_change].undo(image)
	_last_action = "undo"
func redo():
	print(current_change, " ", changes.size())
	if current_change == changes.size(): return
	changes[current_change].redo(image)
	current_change += 1
	_last_action = "redo"
#2/2 -undo-> 1/2 -redo-> 2/2
