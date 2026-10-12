extends Control

# This node can exist without being the child of a uniform_window node
@onready var u_window: Node = get_parent()
var u_size: Vector2 = Vector2(96,32)
var u_type: Variant.Type

func set_value(value: bool) -> void:
	$CheckBox.button_pressed = value
	u_window.change_value(value)
	pass

func _on_check_box_toggled(toggled_on: bool) -> void:
	if toggled_on:
		$CheckBox.text = "TRUE"
	else:
		$CheckBox.text = "FALSE"
	u_window.change_value(toggled_on)
	pass # Replace with function body.
