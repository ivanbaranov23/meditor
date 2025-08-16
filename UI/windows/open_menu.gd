extends FileDialog

var mouse_capture = 0



func _on_file_selected(path: String) -> void:
	FileLoader.load_file(path)
	Controller.global_locked -= mouse_capture
	mouse_capture = 0


func _on_files_selected(paths: PackedStringArray) -> void:
	for file in paths:
		_on_file_selected(file)


func _on_close_requested() -> void:
	hide()
	Controller.global_locked -= mouse_capture
	mouse_capture = 0


func _on_about_to_popup() -> void:
	mouse_capture += 1
	Controller.global_locked += 1
