extends Window


@onready var width_text: LineEdit = $VBoxContainer/w/width
@onready var height_text: LineEdit = $VBoxContainer/h/height
@onready var im_name_text: LineEdit = $VBoxContainer/name/name

var image_size : Vector2i = Vector2i.ZERO
var im_name : String = ""

func _ready() -> void:
	_make_random_name()
	
	im_name_text.text = im_name
	_on_width_text_submitted("16")
	_on_height_text_submitted("16")
func _make_random_name() -> void:
	im_name = char( 'A'.unicode_at(0) + randi()%26 ) + char( 'a'.unicode_at(0) + randi()%26 ) + str(randi() % 1000)


func _set_value_i(w : bool, value : int) -> void:
	print(value)
	if w:
		image_size.x = value
		#width_text.text = str(value)
	else:
		image_size.y = value
		#height_text.text = str(value)
		

func _set_value_s(w : bool, value : String) -> int:
	
	var i = value.to_int()
	if i > 0:
			_set_value_i(w, i)
			return i
	else:
			_set_value_i(w, 1)
			return 1
	

func _on_width_text_changed(new_text: String) -> void:
	_set_value_s(true, new_text)
func _on_height_text_changed(new_text: String) -> void:
	_set_value_s(false, new_text)
func _on_width_text_submitted(new_text: String) -> void:
	width_text.text = str(_set_value_s(true, new_text))
func _on_height_text_submitted(new_text: String) -> void:
	height_text.text = str(_set_value_s(false, new_text))

func _on_name_text_submitted(new_text: String) -> void:
	im_name = new_text
	

@onready var info: Label = $VBoxContainer/info
func _on_create_pressed() -> void:
	print(im_name)
	info.text = ""
	#if im_name in Controller.images:
		#info.text = "Image with this name already opened in current space"
		#return
	
	Controller.create_empty_image(im_name, image_size.x, image_size.y)
	hide()
	reset()
func reset() -> void:
	_on_width_text_submitted("16")
	_on_height_text_submitted("16")
	_make_random_name()
	im_name_text.text = im_name
