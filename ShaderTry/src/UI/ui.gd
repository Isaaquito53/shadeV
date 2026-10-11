#@tool
extends Control

# XML to CodeHighlights Tool -----------------------------------------------------------------------
"""
@export_tool_button("Load xml syntax higlights") var load_xml_button: Callable = _read_xml
@export var xml_file: String

@onready var code_keywords: CodeHighlighter = get_node("Code").syntax_highlighter
var keyword_color: Color = Color(1.0, 0.502, 0.0, 1.0)

func _read_xml(xml_file: String) -> void:
	var parser: XMLParser = XMLParser.new()
	parser.open(xml_file)
	while parser.read() != ERR_FILE_EOF:
		if parser.get_node_type() == XMLParser.NODE_ELEMENT:
			var node_name: String = parser.get_node_name()
			var attributes_dict: Dictionary = {}
			for idx in range(parser.get_attribute_count()):
				attributes_dict[parser.get_attribute_name(idx)] = parser.get_attribute_value(idx)
			if "KeyWord" in node_name:
				code_keywords.add_keyword_color(attributes_dict["name"], keyword_color)
				#print(">>> ", attributes_dict["name"], " added")
	pass
"""

# UI CODE MANAGER ==================================================================================

# var current_file_name - current filename used to display it and manage the code and shader
var current_file_name: String = ""
var canvas_item_shader_template: String = "shader_type canvas_item;
void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
"


# > CUSTOM LOGGER ----------------------------------------------------------------------------------
# func _change_error_message - used to display an error info message
func _change_error_message(message: String) -> void:
	$Canvas/ErrorInfoLabel.text = message
	pass
# class CustomLogger - used to manage compile shader errors and inform the user
class CustomLogger extends Logger:
	# Note that this method is not called for messages that use
	# `push_error()` and `push_warning()`, even though these are printed to stderr.
	func _log_message(message: String, _error: bool) -> void:
		# Do something with `message`.
		# `error` is `true` for messages printed to the standard error stream (stderr) with `print_error()`.
		# Note that this method will be called from threads other than the main thread, possibly at the same
		# time, so you will need to have some kind of thread-safety as part of it, like a Mutex.
		print("Log message: ", message)
		pass

	# func _log_error - Display the error, showing the line and the error information
	func _log_error(
			_function: String,
			_file: String,
			line: int,
			code: String,
			_rationale: String,
			_editor_notify: bool,
			error_type: int,
			_script_backtraces: Array[ScriptBacktrace]
	) -> void:
		# Do something with the error. The error text is in `rationale`.
		# See the Logger class reference for details on other parameters.
		# Note that this method will be called from threads other than the main thread, possibly at the same
		# time, so you will need to have some kind of thread-safety as part of it, like a Mutex.
		if error_type == ERROR_TYPE_SHADER:
			var error_message: String = "Error at: Line:"+ str(line)+ ". " + code
			#print(error_message)
			#print(code)
			Ui._change_error_message(error_message)
		pass

# Use `_init()` to initialize the logger as early as possible, which ensures that messages
# printed early are taken into account. However, even when using `_init()`, the engine's own
# initialization messages are not accessible.
func _init() -> void:
	OS.add_logger(CustomLogger.new())

# > SHADER MENU ------------------------------------------------------------------------------------
# func _setup_shader_menu() - Used to add items and connet the "id_pressed" signal
func _setup_shader_menu() -> void:
	$ShaderMenu.get_popup().add_theme_font_size_override("font_size", 24)
	var font:FontFile = load("res://assets/Fonts/Kenney Pixel.ttf")
	$ShaderMenu.get_popup().add_theme_font_override("font", font)
	# Create options
	$ShaderMenu.get_popup().add_item("Screenshot")
	# Shader transformations submenu
	var transform_submenu: PopupMenu = PopupMenu.new()
	transform_submenu.add_theme_font_size_override("font_size", 24)
	transform_submenu.add_theme_font_override("font", font)
	transform_submenu.add_item("Reset position")
	transform_submenu.add_item("Reset scale")
	transform_submenu.add_item("Reset all transformations")
	$ShaderMenu.get_popup().add_submenu_node_item("Reset Transformations", transform_submenu)
	# Shader uniforms submenu
	var uniforms_submenu: PopupMenu = PopupMenu.new()
	uniforms_submenu.add_theme_font_size_override("font_size", 24)
	uniforms_submenu.add_theme_font_override("font", font)
	$ShaderMenu.get_popup().add_submenu_node_item("Uniforms", uniforms_submenu)
	# Connect shader transformations submenu  to decision function
	transform_submenu.id_pressed.connect(_on_shader_transform_items_pressed)
	# Connet to decision function
	$ShaderMenu.get_popup().id_pressed.connect(_on_shader_items_pressed)
	pass

# func _on_shader_items_pressed - called when an item inside ShaderMenu is clicked
func _on_shader_items_pressed(id: int) -> void:
	if id == 0:
		$SaveScreenshotDialog.popup()
		#$SaveScreenshotDialog.popup()
	pass

# func _on_shader_transform_items_pressed - called when an item inside ShaderTransformationSubmenu is clicked
func _on_shader_transform_items_pressed(id: int) -> void:
	if id == 0:
		$Canvas.position = Vector2(648,88)
	elif id == 1:
		$Canvas.scale = Vector2(1,1)
	elif id == 2:
		$Canvas.position = Vector2(648,88)
		$Canvas.scale = Vector2(1,1)
	pass

# func _add_shader_uniform - Adds a new option to manipulate a uniform variable
func _add_shader_uniforms() -> void:
	for uni in $Canvas.material.shader.get_shader_uniform_list():
		$ShaderMenu.get_popup().get_item_submenu_node(2).add_item(uni["name"])
	if not $ShaderMenu.get_popup().get_item_submenu_node(2).id_pressed.is_connected(_on_shader_uniforms_items_pressed):
		$ShaderMenu.get_popup().get_item_submenu_node(2).id_pressed.connect(_on_shader_uniforms_items_pressed)
	pass

# func _on_shader_uniforms_items_pressed - called when an item inside ShaderUniformsSubMenu is clicked
func _on_shader_uniforms_items_pressed(id: int) -> void:
	var u_name: String = $Canvas.material.shader.get_shader_uniform_list()[id]["name"]
	var u_type: int = $Canvas.material.shader.get_shader_uniform_list()[id]["type"]
	if not has_node(u_name):
		var u_window: Window = preload("res://src/UniformWindow/uniform_window.tscn").instantiate()
		u_window.create_uniform(u_name, u_type, id, $Canvas.material.get_shader_parameter(u_name))
		u_window.position = Vector2(600,600)
		add_child(u_window)
	get_node(u_name).show()
	pass

# func _update_uniforms_from_window - updates the uniforms of the shader with the uniform_window value
func _update_uniforms_from_window() -> void:
	for uni in $Canvas.material.shader.get_shader_uniform_list():
		var u_name: String = uni["name"]
		if has_node(u_name):
			var u_window: Window = get_node(u_name)
			if u_window.uniform_value != null:
				$Canvas.material.set_shader_parameter(u_name, u_window.uniform_value)
	pass

# func _remove_all_uniform_windows - removes every existing unifrom window
func _remove_all_uniform_windows(shader: Shader) -> void:
	# "shader" is the new shader, $Canvas.material.shader is the current shader, the one that will be replaced
	if $Canvas.material.shader != null and shader != null:
		for uni in $Canvas.material.shader.get_shader_uniform_list():
			if uni not in shader.get_shader_uniform_list():
				var u_window: Window = get_node(uni["name"])
				if u_window != null:
					remove_child(u_window)
	pass

# func _change_current_filename - Used when the shader is changed
func _change_current_filename(path: String, message: String = "") -> void:
	current_file_name = path
	if message.is_empty():
		$CurrentFileName.text = path
	else:
		$CurrentFileName.text = message
	pass

# func _create_new_shader() - Used to create a blank shader
func _create_new_shader() -> void:
	$Code.text = ""
	_change_current_filename("","No shader file selected")
	_load_shader_from_file(current_file_name)
	pass

# func _on_save_screenshot_dialog_file_selected - Called to choose the screenshot path.
func _on_save_screenshot_dialog_file_selected(path: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	var image_size: Vector2 = get_viewport().get_texture().get_image().get_size()
	var image_upscale: Vector2 = image_size / Vector2(1280, 720)
	var canvas_center: Vector2 = $Canvas.position + $Canvas.size/2
	var canvas_pos: Vector2 = canvas_center - $Canvas.size * $Canvas.scale/2
	var original_rect: Rect2i = Rect2i( canvas_pos*image_upscale, $Canvas.size * $Canvas.scale*image_upscale)
	image = image.get_region(original_rect)
	if path.get_extension() == "png":
		image.save_png(path)
	elif path.get_extension() == "jpg":
		image.save_jpg(path)
	pass

# > FILE MENU --------------------------------------------------------------------------------------
func _setup_file_menu() -> void:
	$FileMenu.get_popup().add_theme_font_size_override("font_size", 24)
	var font:FontFile = load("res://assets/Fonts/Kenney Pixel.ttf")
	$FileMenu.get_popup().add_theme_font_override("font", font)
	# Create options
	$FileMenu.get_popup().add_item("Open File...")
	$FileMenu.get_popup().add_item("Save File As...")
	$FileMenu.get_popup().add_item("Create New empty Shader")
	$FileMenu.get_popup().add_item("Load Shader Template")
	# Connet to decision function
	$FileMenu.get_popup().id_pressed.connect(_on_file_items_pressed)
	pass
	
func _on_file_items_pressed(id: int) -> void:
	if id == 0:
		_on_open_file_pressed()
	elif id == 1:
		_on_save_file_pressed()
	elif id == 2:
		_create_new_shader()
	elif id == 3:
		$Canvas/ErrorInfoLabel.text = ""
		$Code.text = ""
		_change_current_filename("","No shader file selected")
		var shader_template: String = canvas_item_shader_template
		_load_shader_from_code(shader_template)
		$Code.text = shader_template
	pass

# > SHADER LOADING ---------------------------------------------------------------------------------
# func _load_shader_from_code - Loads the shader_code. If it has an error it will be displayed 
func _load_shader_from_code(shader_code: String) -> void:
	var shader_material: ShaderMaterial = ShaderMaterial.new()
	var shader: Shader = Shader.new()
	shader.code = shader_code
	shader_material.shader = shader
	# Delete uniform windows
	_remove_all_uniform_windows(shader)
	$Canvas.material = shader_material
	# Reset shader uniforms submenu
	$ShaderMenu.get_popup().get_item_submenu_node(2).clear()
	# Load shader uniforms into the submenu
	_add_shader_uniforms()
	_update_uniforms_from_window()
	pass

# func _load_shader_from_file - Loads the shader_file as a .gdshader. 
# anyways.
func _load_shader_from_file(shader_file: String) -> void:
	var f: FileAccess
	var shader_text: String
	if shader_file.is_empty():
		$Canvas/ErrorInfoLabel.text = "No shader selected or programmed"
		shader_text = ""
	else:
		$Canvas/ErrorInfoLabel.text = ""
		f = FileAccess.open(shader_file, FileAccess.READ)
		shader_text = f.get_as_text()
		f.close()
	_load_shader_from_code(shader_text)
	pass

# func _on_open_file_dialog_file_selected - Called to show an "OpenFile" dialog. 
# It gets the selected file path
func _on_open_file_dialog_file_selected(path: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	$Code.text = f.get_as_text()
	f.close()
	_change_current_filename(path)
	_load_shader_from_file(path)
	pass

# func _on_save_file_as_dialog_file_selected - Called to show an "SaveAFile" dialog. 
# It gets the selected file path
func _on_save_file_as_dialog_file_selected(path: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string($Code.text)
	f.close()
	_change_current_filename(path)
	_load_shader_from_file(current_file_name)
	pass

# func _on_open_file_pressed() - Called when the OpenFile option is pressed.
# It will popup the OpenFileDialog, activating the _on_open_file_dialog_file_selected function
func _on_open_file_pressed() -> void:
	$OpenFileDialog.popup()
	pass

# func _on_save_file_pressed() - Called when the SaveFile option is pressed.
# It will popup the SaveFileAsDialog, activating the _on_save_file_as_dialog_file_selected function
func _on_save_file_pressed() -> void:
	$SaveFileAsDialog.popup()
	pass

# Called when the node enters the scene tree for the first time ------------------------------------
func _ready() -> void:
	_setup_file_menu()
	_setup_shader_menu()
	_create_new_shader()
	#xml_file = "res://assets/xmls/gdshader.xml"
	#_read_xml()
	#_load_shader_from_file("res://src/UI/rect2.gdshader")
	#get_viewport().focus_entered.connect(_on_window_focus_in)
	#get_viewport().focus_exited.connect(_on_window_focus_out)
	pass
"""
func _on_window_focus_in() -> void:
	visible = true
	pass

func _on_window_focus_out() -> void:
	visible = false
	pass
"""

# > CODE FONT BUTTONS ------------------------------------------------------------------------------
var font_size_step: int = 4

# func _on_increase_font_pressed() - Called to increase (+16) the code's fontsize
func _on_increase_font_pressed() -> void:
	var font_size: int = $Code.get_theme_font_size("font_size")
	if font_size+font_size_step < 64:
		$Code.add_theme_font_size_override("font_size", font_size+font_size_step)
	pass

# func _on_decrease_font_pressed() - Called to decrease (-16) the code's fontsize
func _on_decrease_font_pressed() -> void:
	var font_size: int = $Code.get_theme_font_size("font_size")
	if font_size-font_size_step > 0:
		$Code.add_theme_font_size_override("font_size", font_size-font_size_step)
	pass

# > CANVAS -----------------------------------------------------------------------------------------
func _on_moving_canvas(current_mouse_pos: Vector2) -> void:
	$Canvas.position = current_mouse_pos - $Canvas.size/2
	pass

func _on_scaledown_canvas() -> void:
	$Canvas.scale *= 0.9

func _on_scaleup_canvas() -> void:
	$Canvas.scale *= 1.1

# Called when an InputEvent is detected.
# Used to manage shortcuts.
func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_pressed("control"):
		if Input.is_action_just_pressed("save"):
			if current_file_name.is_empty():
				_on_save_file_pressed()
			else:
				_on_save_file_as_dialog_file_selected(current_file_name)
			#print("Saving at... ", current_file_name)
			pass
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_on_moving_canvas(get_global_mouse_position())
			pass
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_WHEEL_DOWN):
			_on_scaledown_canvas()
			pass
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_WHEEL_UP):
			_on_scaleup_canvas()
			pass
