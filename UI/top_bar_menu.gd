extends HBoxContainer
class_name Top_bar_menu

@onready var file: MenuButton = $File
@onready var sprite: MenuButton = $Sprite

enum FILE_BUTTONS {
	New = 0,
	Open,
	Save,
	Saveas,
	
	Export
}

signal new_image_pressed()
signal open_pressed()
signal save_pressed()

func _ready() -> void:
	_add_file_button()
	_add_sprite_button()


func _add_file_button():
	var file_button : PopupMenu = file.get_popup()
	file_button.add_item("New", FILE_BUTTONS.New)
	file_button.add_item("Open", FILE_BUTTONS.Open)
	file_button.add_separator()
	file_button.add_item("Save", FILE_BUTTONS.Save)
	file_button.add_item("Save as...", FILE_BUTTONS.Saveas)
	
	var save_submenu = PopupMenu.new()
	save_submenu.add_item("png", 20)
	save_submenu.add_item("medf", 21)
	
	file_button.add_child(save_submenu)
	file_button.add_submenu_item("export", save_submenu.get_name())
	
	#add_child(file_button)
	file_button.id_pressed.connect(_on_file_button_pressed)
	save_submenu.id_pressed.connect(_on_file_button_pressed)
func _add_sprite_button():
	var sprite_button = sprite.get_popup()
	sprite_button.add_item("Canvas size", 0)
	sprite_button.add_item("Sprite size", 1)
	
	#add_child(sprite_button)


func _on_file_button_pressed(id : int):
	match id:
		FILE_BUTTONS.New:
			new_image_pressed.emit()
		FILE_BUTTONS.Open:
			open_pressed.emit()
		FILE_BUTTONS.Save:
			var s = File_saver.new()
			s.save_medf("res://exports/test.medf", Controller.get_current_image())
		FILE_BUTTONS.Saveas:
			pass
