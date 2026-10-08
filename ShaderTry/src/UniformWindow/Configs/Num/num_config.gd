extends Control

# This node can exist without being the child of a uniform_window node
@onready var u_window: Node = get_parent()
var u_size: Vector2 = Vector2(420,48)
var u_type: Variant.Type 

func set_value(value: Variant) -> void:
	$Value.text = str(value)
	$HSlider.value = value
	u_window.change_value(value)
	pass

func _on_h_slider_value_changed(value: float) -> void:
	$Value.text = str(value)
	u_window.change_value(value)
	pass # Replace with function body.

func _on_min_value_text_submitted(new_text: String) -> void:
	if new_text.is_valid_int() and u_type == TYPE_INT:
		$HSlider.min_value = new_text.to_int()
	elif new_text.is_valid_float() and u_type == TYPE_FLOAT:
		$HSlider.min_value = new_text.to_float()
	pass # Replace with function body.

func _on_step_text_submitted(new_text: String) -> void:
	if new_text.is_valid_int() and u_type == TYPE_INT:
		$HSlider.step = new_text.to_int()
	elif new_text.is_valid_float() and u_type == TYPE_FLOAT:
		$HSlider.step = new_text.to_float()
	pass # Replace with function body.

func _on_max_value_text_submitted(new_text: String) -> void:
	if new_text.is_valid_int() and u_type == TYPE_INT:
		$HSlider.max_value = new_text.to_int()
	elif new_text.is_valid_float() and u_type == TYPE_FLOAT:
		$HSlider.max_value = new_text.to_float()
	pass # Replace with function body.

func _on_value_text_submitted(new_text: String) -> void:
	if new_text.is_valid_int() and u_type == TYPE_INT:
		$HSlider.value = new_text.to_int()
		u_window.change_value($HSlider.value)
	elif new_text.is_valid_float() and u_type == TYPE_FLOAT:
		$HSlider.value = new_text.to_float()
		u_window.change_value($HSlider.value)
	pass # Replace with function body.
