extends Node

var Saver_script = preload("res://file_sys/medf_versions/1.gd")

func load_file(file_name : String):
	if FileAccess.file_exists(file_name):
		if file_name.ends_with(".png"):
			var t = Image.load_from_file(file_name)
			Controller.create_from_image_file(file_name, t)
		elif file_name.ends_with(".medf"):
			print("loading ", file_name)
			var saver = Saver_script.new()
			var f = FileAccess.open(file_name, FileAccess.READ)
			
			var raw = JSON.parse_string(f.get_as_text())
			print(f.get_as_text())
			var image = saver.file_to_image(raw)
			
			Controller.add_image(image)
