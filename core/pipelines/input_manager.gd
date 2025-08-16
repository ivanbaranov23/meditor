extends Node
#listening to all inputs and catagorize it

var last_inputs : Array[String] = []
var pressed_inputs : Array[String] = []

var last_input_time : float = 0.0
const INPUT_MEMORY_TIME_LIMIT : float = 0.4
const INPUT_MEMORY_LIMIT : int = 10

const ACTION_TO_LISTEN : Array[String] = [
	"left_click", "right_click",
	
	"layer", "frame",
	"add", "delete", "duplicate", "duplicate_minor"
]

class Mouse_input:
	var left : bool = true
	var just_released : bool = false
	var just_pressed : bool = false
	var double : bool = false
	
	var global_position : Vector2
	var local_position : Vector2i

var mouse_grabbers_number : int = 0

func _process(delta: float) -> void:
	last_input_time += delta
	if (last_input_time > INPUT_MEMORY_TIME_LIMIT) and !last_inputs.is_empty():
		last_inputs.clear()
	
	#print("action: ", event.action)
	for action in ACTION_TO_LISTEN:
		if Input.is_action_just_pressed(action):
				last_inputs.push_front(action)
				last_input_time = 0.0
				if last_inputs.size() > INPUT_MEMORY_LIMIT:
					last_inputs.resize(INPUT_MEMORY_LIMIT)
				print(last_inputs)

var _last_button_left = true
func is_left_button() -> bool:
	if Input.is_action_pressed("left_click"): 
		_last_button_left = true
		return true
	if Input.is_action_pressed("right_click"): 
		_last_button_left = false
		return false
	return _last_button_left
func get_mouse_input() -> Mouse_input:
	if Input.is_action_just_released("any_click"):
		
		var mi = Mouse_input.new()
		mi.left = is_left_button()
		mi.just_released = true
		
		mi.global_position = get_mouse_pos()
		return mi
	elif Input.is_action_pressed("any_click"):
		var mi = Mouse_input.new()
		mi.left = is_left_button()
		if mi.left:
			mi.just_pressed = Input.is_action_just_pressed("left_click")
			mi.double = check_for_double("left_click")
		else:
			mi.just_pressed = Input.is_action_just_pressed("right_click")
			mi.double = check_for_double("right_click")
		
		mi.global_position = get_mouse_pos()
		return mi
	
	return null

func check_for_input(inp : String) -> bool:
	return inp in last_inputs
func check_for_inputs(inps : Array[String]) -> bool:
	for i in inps:
		if !(i in last_inputs):
			return false
	return true
func check_for_double(inp : String) -> bool:
	var num = 0
	for i in last_inputs:
		if i == inp:
			num += 1
	return num >= 2

func clear_inputs() -> void:
	last_inputs.clear()


func get_number_input() -> int:
	for i in range(9):
		if Input.is_action_pressed(str(i+1)):
			return i
	if Input.is_action_pressed("0"):
		return 9
	return -1
func get_arrow_direction():
	return Input.get_vector(
		"left", "right",
		"down", "up"
	)


var mouse_provider
func get_mouse_pos() -> Vector2:
	return mouse_provider.get_local_mouse_position()
func get_mouse_posi() -> Vector2i:
	return Vector2i(mouse_provider.get_local_mouse_position())
