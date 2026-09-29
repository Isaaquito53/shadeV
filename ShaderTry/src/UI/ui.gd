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


# > CUSTOM LOGGER ----------------------------------------------------------------------------------
# func _change_error_message - used to display an error info message
func _change_error_message(message: String) -> void:
	$ErrorInfoLabel.text = message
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
	# Create options
	$ShaderMenu.get_popup().add_item("Create New empty Shader")
	$ShaderMenu.get_popup().add_item("Screenshot")
	# Connet to decision function
	$ShaderMenu.get_popup().id_pressed.connect(_on_shader_items_pressed)
	pass

# func _on_shader_items_pressed - called when an item inside ShaderMenu is clicked
func _on_shader_items_pressed(id: int) -> void:
	if id == 0:
		_create_new_shader()
	elif id == 1:
		$SaveScreenshotDialog.popup()
		#$SaveScreenshotDialog.popup()
	pass

# func _change_current_filename - Used when the shader is changed
func _change_current_filename(path: String) -> void:
	$CurrentFileName.text = path
	pass

# func _create_new_shader() - Used to create a blank shader
func _create_new_shader() -> void:
	$Code.text = ""
	current_file_name = ""
	_change_current_filename(current_file_name)
	_load_shader(current_file_name)
	pass

# func _on_save_screenshot_dialog_file_selected - Called to choose the screenshot path.
func _on_save_screenshot_dialog_file_selected(path: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	image = image.get_region(Rect2i( Vector2i(552,48) , Vector2i(600,600) ))
	if path.get_extension() == "png":
		image.save_png(path)
	elif path.get_extension() == "jpg":
		image.save_jpg(path)
	pass

# > CODE FONT BUTTONS ------------------------------------------------------------------------------
# func _on_increase_font_pressed() - Called to increase (+16) the code's fontsize
func _on_increase_font_pressed() -> void:
	var font_size: int = $Code.get_theme_font_size("font_size")
	if font_size+16 < 64:
		$Code.add_theme_font_size_override("font_size", font_size+16)
	pass

# func _on_decrease_font_pressed() - Called to decrease (-16) the code's fontsize
func _on_decrease_font_pressed() -> void:
	var font_size: int = $Code.get_theme_font_size("font_size")
	if font_size-16 > 0:
		$Code.add_theme_font_size_override("font_size", font_size-16)
	pass

# > SHADER LOADING ---------------------------------------------------------------------------------
# func _load_shader - Loads the shader_file as a .gdshader. If it has an error it will be displayed 
# anyways.
func _load_shader(shader_file: String) -> void:
	var f: FileAccess
	var shader_text: String
	if shader_file.is_empty():
		$ErrorInfoLabel.text = "No shader selected or programmed"
		shader_text = ""
	else:
		$ErrorInfoLabel.text = ""
		f = FileAccess.open(shader_file, FileAccess.READ)
		shader_text = f.get_as_text()
	var shader_material: ShaderMaterial = ShaderMaterial.new()
	var shader: Shader = Shader.new()
	shader.code = shader_text
	shader_material.shader = shader
	$Canvas.material = shader_material
	pass

# func _on_open_file_dialog_file_selected - Called to show an "OpenFile" dialog. 
# It gets the selected file path
func _on_open_file_dialog_file_selected(path: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	$Code.text = f.get_as_text()
	current_file_name = path
	_change_current_filename(path)
	_load_shader(path)
	pass

# func _on_save_file_as_dialog_file_selected - Called to show an "SaveAFile" dialog. 
# It gets the selected file path
func _on_save_file_as_dialog_file_selected(path: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string($Code.text)
	current_file_name = path
	_change_current_filename(path)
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
	$ErrorInfoLabel.text = "No shader selected or programmed"
	_setup_shader_menu()
	#xml_file = "res://assets/xmls/gdshader.xml"
	#_read_xml()
	#_load_shader("res://src/UI/rect2.gdshader")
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

# Called when an InputEvent is detected.
# Used to manage shortcuts.
func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_pressed("control"):
		if Input.is_action_just_pressed("save"):
			if current_file_name.is_empty():
				_on_save_file_pressed()
				_load_shader(current_file_name)
			else:
				_on_save_file_as_dialog_file_selected(current_file_name)
				_load_shader(current_file_name)
			#print("Saving at... ", current_file_name)
			pass
