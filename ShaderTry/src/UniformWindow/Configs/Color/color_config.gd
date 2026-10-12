extends Control

# This node can exist without being the child of a uniform_window node
@onready var u_window: Node = get_parent()
var u_size: Vector2 = Vector2(367.*0.75,683.*0.75)
var u_type: Variant.Type

func set_value(value: Variant) -> void:
	if u_type == TYPE_VECTOR3:
		$ColorPicker.color = value
		u_window.change_value(value)
	elif u_type == TYPE_VECTOR4:
		$ColorPicker.color.rgba = value
		u_window.change_value(value)
	pass


func _on_color_picker_color_changed(color: Color) -> void:
	if u_type == TYPE_VECTOR3:
		u_window.change_value(color)
	elif u_type == TYPE_VECTOR4:
		u_window.change_value(color)
	pass # Replace with function body.
