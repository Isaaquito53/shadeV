extends Control

# This node can exist without being the child of a uniform_window node
@onready var u_window: Node = get_parent()
var u_size: Vector2 = Vector2(348,32)
var u_type: Variant.Type

func set_value(_value: bool) -> void:
	pass

func _on_button_pressed() -> void:
	$TextureDialog.popup()
	pass # Replace with function body.

func _on_texture_dialog_file_selected(path: String) -> void:
	# Load image
	var image: Image = Image.new()
	image.load(path)
	var image_size: Vector2i = image.get_size()
	# Convert to ImageTexture
	var t: ImageTexture = ImageTexture.create_from_image(image)
	var u_texture: ImageTexture = t
	$Label.text = path
	u_window.change_value(u_texture)
	# Set demo image
	$Image.texture = t
	$Image.position = image_size/2 + Vector2i(0, 32)
	pass # Replace with function body.
