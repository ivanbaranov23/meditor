extends Window

var image : Med_image

@onready var name_str: LineEdit = $V/name/name
#@onready var width: LineEdit = $V/w/width
#@onready var height: LineEdit = $V/h/height
@onready var apply: Button = $V/apply



func _ready() -> void:
	apply.shortcut = Shortcut.new()
	apply.shortcut.events.append(
		InputEventAction.new()
	)
	apply.shortcut.events[0].action = "ui_accept"


func set_image(im : Med_image) -> void:
	image = im
	display()


func display() -> void:
	name_str.text = image.name
	#width.text = str(image.size.x)
	#height.text = str(image.size.y)


func _on_apply_pressed() -> void:
	image.name = name_str.text
	#var x = width.text
	#var y = height.text
	#var im_size = image.size
	#if (x.is_valid_int() and int(x) > 0): im_size.x = int(x)
	#if (y.is_valid_int() and int(y) > 0): im_size.y = int(y)
	#
	#var resize = Med_image.Resize_data.new()
	#resize.canvas_only = true
	#resize.size = im_size
	#resize.left = 0
	#resize.top = 0
	#
	#image.resize(resize)
	Controller.global_locked -= 1
	hide()


func _on_about_to_popup() -> void:
	print("popup")
	Controller.global_locked += 1
func _on_close_requested() -> void:
	Controller.global_locked -= 1
	hide()


func _on_copy_pressed() -> void:
	Controller.global_locked -= 1
	Controller.make_duplicate(image)
	hide()
