extends Node
class_name File_saver

var Saver_script = preload("res://file_sys/medf_versions/1.gd")

func save_png():
	
	pass

func save_medf(path : String, image : Med_image):
	var saver = Saver_script.new()
	var data : Dictionary = saver.image_to_file(image)
	
	var f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(str(data))
	f.close()
