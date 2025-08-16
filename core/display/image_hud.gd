extends Control

@onready var holder = get_parent()
@onready var edit: Label = $C/H/edit

@onready var image_settings: Window = $image_settings

var image : Med_image

signal start_moving
signal stop_moving

signal start_resizing
signal stop_resizing

signal pinned




func set_image(im : Med_image) -> void:
	image = im
	edit.text = image.name
	image_settings.set_image(image)
func _on_edit_text_changed(new_text: String) -> void:
	image.name = new_text



func _process(_delta: float) -> void:
	scale = Vector2(1.0, 1.0) / (holder.scale.x)


func _on_pin_toggled(_toggled_on: bool) -> void:
	pinned.emit()


func _on_settings_pressed() -> void:
	image_settings.popup()
