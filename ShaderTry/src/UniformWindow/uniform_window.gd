extends Window

var id: int = -1
var uniform_value: Variant

func create_uniform(u_name: String, u_type: Variant.Type, u_id: int, u_value: Variant) -> void:
	name = u_name
	title = u_name
	id = u_id
	var config: Node
	# TODO: Fix type detection
	if u_type == TYPE_BOOL:
		config = preload("res://src/UniformWindow/Configs/Bool/bool_config.tscn").instantiate()
	elif u_type == TYPE_INT or u_type == TYPE_FLOAT:
		config = preload("res://src/UniformWindow/Configs/Num/num_config.tscn").instantiate()
		config.u_type = u_type
	add_child(config)
	size = config.u_size
	if u_value != null:
		config.set_value(u_value)
	pass

func _on_close_requested() -> void:
	hide()
	pass # Replace with function body.

func change_value(value: Variant) -> void:
	uniform_value = value
	Ui.get_node("Canvas").material.set_shader_parameter(name, value)
	title = name + " = " + str(value)
	pass # Replace with function body.
