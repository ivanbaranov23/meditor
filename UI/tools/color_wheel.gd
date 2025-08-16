extends Control

var hue : float = 0.0
var saturation : float = 1.0
var vibrancy : float = 1.0
var transparency : float = 1.0

@onready var sv_rect: ColorRect = $V/rect
@onready var hue_rect: TextureRect = $V/hue
@onready var transparency_rect: TextureRect = $V/transparency

@onready var left: ColorRect = $V/h/left/c
@onready var right: ColorRect = $V/h/right/c

var bicolor : Bicolor

enum CW_mode {
	idle,
	sv,
	hue,
	transparency
}
var mode : CW_mode = CW_mode.idle

func _ready() -> void:
	bicolor = Bicolor.new()
	Controller.current_color = bicolor
	
	set_color(Color.WHITE)
	left.color = Color.WHITE
	right.color = Color.TRANSPARENT
	bicolor.c1 = Color.WHITE
	bicolor.c2 = Color.TRANSPARENT
func _process(_delta: float) -> void:
	if mode != CW_mode.idle:
		if Input.is_action_just_released("any_click"):
			_set_mode(CW_mode.idle)
	
	match mode:
		CW_mode.sv:
			_set_sv_from_mouse(Input.is_action_pressed("left_click"))
		CW_mode.hue:
			_set_hue_from_mouse(Input.is_action_pressed("left_click"))
		CW_mode.transparency:
			_set_transparency_from_mouse(Input.is_action_pressed("left_click"))
	
	



func set_color(c : Color) -> void:
	hue = c.h
	saturation = c.s
	vibrancy = c.v
	transparency = c.a
func get_color() -> Color:
	return Color.from_hsv(hue, saturation, vibrancy, transparency)


func _update_color(left_one : bool):
	if left_one:
		bicolor.c1 = get_color()
		left.color = get_color()
	else:
		bicolor.c2 = get_color()
		right.color = get_color()


func _set_sv_from_mouse(left_click : bool) -> void:
	var mpos = sv_rect.get_local_mouse_position() / sv_rect.size
	saturation = clamp(mpos.x, 0.0, 1.0)
	vibrancy = clamp(1.0 - mpos.y, 0.0, 1.0)
	_update_color(left_click)
func _set_hue_from_mouse(left_click : bool) -> void:
	var mpos = hue_rect.get_local_mouse_position().x / hue_rect.size.x
	hue = clamp(mpos, 0.0, 1.0)
	sv_rect.material.set_shader_parameter("hue", hue)
	_update_color(left_click)
func _set_transparency_from_mouse(left_click : bool) -> void:
	var mpos = transparency_rect.get_local_mouse_position().x / transparency_rect.size.x
	transparency = clamp(mpos, 0.0, 1.0)
	_update_color(left_click)


func _on_rect_gui_input(event: InputEvent) -> void:
	if event.is_action("any_click") and (mode == CW_mode.idle):
		_set_mode(CW_mode.sv)
		_set_sv_from_mouse(event.is_action("left_click"))
func _on_hue_gui_input(event: InputEvent) -> void:
	if event.is_action("any_click") and (mode == CW_mode.idle):
		_set_mode(CW_mode.hue)
		_set_hue_from_mouse(event.is_action("left_click"))
func _on_transparency_gui_input(event: InputEvent) -> void:
	if event.is_action("any_click") and (mode == CW_mode.idle):
		_set_mode(CW_mode.transparency)
		_set_transparency_from_mouse(event.is_action("left_click"))

func _set_mode(new_mode : CW_mode) -> void:
	if mode == CW_mode.idle:
		InputManager.mouse_grabbers_number += 1
	else:
		InputManager.mouse_grabbers_number -= 1
	mode = new_mode
