extends Undoable_change
class_name Cell_change

var changed_cells : Dictionary = {}
#cells[vector2i] = [cell_prev, cell_new]



func undo(image : Med_image) -> void:
	for pos in changed_cells:
		image.set_cell(pos.x, pos.y, changed_cells[pos][0])

func redo(image : Med_image) -> void:
	for pos in changed_cells:
		image.set_cell(pos.x, pos.y, changed_cells[pos][1])

static func from_cells(l : int, f : int, cell1 : Base_cell, cell2 : Base_cell) -> Undoable_change:
	return from_cells_v(Vector2i(l, f), cell1, cell2)
static func from_cells_v(pos : Vector2i, cell1 : Base_cell, cell2 : Base_cell) -> Undoable_change:
	var ans = Cell_change.new()
	ans.changed_cells = {
		pos: [cell1.duplicate_cell(), cell2.duplicate_cell()]
	}
	return ans
static func from_tool_delta():
	pass
