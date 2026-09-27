#@tool
extends Control

"""
@export_tool_button("Load xml syntax higlights") var load_xml_button: Callable = _read_xml
@export var xml_file: String
"""

@onready var code_keywords: CodeHighlighter = get_node("Code").syntax_highlighter

var keyword_color: Color = Color(1.0, 0.502, 0.0, 1.0)
var current_file_name: String = ""

"""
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

func _change_error_message(message: String) -> void:
	$ErrorInfoLabel.text = message
	pass

class CustomLogger extends Logger:
	# Note that this method is not called for messages that use
	# `push_error()` and `push_warning()`, even though these are printed to stderr.
	func _log_message(message: String, error: bool) -> void:
		# Do something with `message`.
		# `error` is `true` for messages printed to the standard error stream (stderr) with `print_error()`.
		# Note that this method will be called from threads other than the main thread, possibly at the same
		# time, so you will need to have some kind of thread-safety as part of it, like a Mutex.
		print("Log message: ", message)
		pass

	func _log_error(
			function: String,
			file: String,
			line: int,
			code: String,
			rationale: String,
			editor_notify: bool,
			error_type: int,
			script_backtraces: Array[ScriptBacktrace]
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
		"""
		else:
			print(file)
			print(function)
			print(line)
			print(code)
			print(rationale)
		"""
		pass

# Use `_init()` to initialize the logger as early as possible, which ensures that messages
# printed early are taken into account. However, even when using `_init()`, the engine's own
# initialization messages are not accessible.
func _init() -> void:
	OS.add_logger(CustomLogger.new())

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$ErrorInfoLabel.text = ""
	#xml_file = "res://assets/xmls/gdshader.xml"
	#_read_xml()
	#_load_shader("res://src/UI/rect2.gdshader")
	#get_viewport().focus_entered.connect(_on_window_focus_in)
	#get_viewport().focus_exited.connect(_on_window_focus_out)
	pass

func _on_window_focus_in() -> void:
	visible = true
	pass

func _on_window_focus_out() -> void:
	visible = false
	pass

func _change_current_filename(path: String) -> void:
	$CurrentFileName.text = path
	pass

func _on_open_file_pressed() -> void:
	$OpenFileDialog.popup()
	pass # Replace with function body.


func _on_save_file_pressed() -> void:
	$SaveFileAsDialog.popup()
	pass # Replace with function body.


func _on_open_file_dialog_file_selected(path: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	$Code.text = f.get_as_text()
	current_file_name = path
	_change_current_filename(path)
	_load_shader(path)
	pass


func _on_save_file_as_dialog_file_selected(path: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string($Code.text)
	current_file_name = path
	_change_current_filename(path)
	pass


func _on_increase_font_pressed() -> void:
	var font_size: int = $Code.get_theme_font_size("font_size")
	if font_size+16 < 64:
		$Code.add_theme_font_size_override("font_size", font_size+16)
	pass


func _on_decrease_font_pressed() -> void:
	var font_size: int = $Code.get_theme_font_size("font_size")
	if font_size-16 > 0:
		$Code.add_theme_font_size_override("font_size", font_size-16)
	pass

func _load_shader(shader_file: String) -> void:
	$ErrorInfoLabel.text = ""
	if not shader_file.is_empty():
		var f: FileAccess = FileAccess.open(shader_file, FileAccess.READ)
		var shader_text: String = f.get_as_text()
		var shader_material: ShaderMaterial = ShaderMaterial.new()
		var shader: Shader = Shader.new()
		shader.code = shader_text
		shader_material.shader = shader
		$Canvas.material = shader_material
	pass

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


func _on_new_shader_pressed() -> void:
	$Code.text = ""
	current_file_name = ""
	pass
