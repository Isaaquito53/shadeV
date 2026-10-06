extends Window

var id: int = -1
var uniform_value: Variant

func _on_close_requested() -> void:
	hide()
	pass # Replace with function body.

func _on_h_slider_value_changed(value: Variant) -> void:
	uniform_value = value
	Ui.get_node("Canvas").material.set_shader_parameter(name, value)
	title = name + " = " + str(value)
	pass # Replace with function body.
