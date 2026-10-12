extends Window

var id: int = -1
var uniform_value: Variant

func create_uniform(u_name: String, u_type: Variant.Type, u_id: int, u_value: Variant) -> void:
	name = u_name
	title = u_name
	id = u_id
	var config: Node
	var n_configs: int = 1 # used to define size of the window for vector configs
	match u_type:
		TYPE_BOOL:
			config = preload("res://src/UniformWindow/Configs/Bool/bool_config.tscn").instantiate()
		TYPE_INT, TYPE_FLOAT:
			config = preload("res://src/UniformWindow/Configs/Num/num_config.tscn").instantiate()
		TYPE_VECTOR2, TYPE_VECTOR2I, TYPE_VECTOR3, TYPE_VECTOR3I, TYPE_VECTOR4, TYPE_VECTOR4I:
			config = preload("res://src/UniformWindow/Configs/Vectors/vector_config.tscn").instantiate()
			n_configs = 2
			match u_type:
				TYPE_VECTOR3I:
					n_configs = 3
				TYPE_VECTOR3:
					n_configs = 1
					config = preload("res://src/UniformWindow/Configs/Color/color_config.tscn").instantiate()
				TYPE_VECTOR4I:
					n_configs = 4
				TYPE_VECTOR4: 
					n_configs = 1
					config = preload("res://src/UniformWindow/Configs/Color/color_config.tscn").instantiate()
		TYPE_OBJECT:
			config = preload("res://src/UniformWindow/Configs/Texture/texture_config.tscn").instantiate()
		# TODO: change vec3 and vec4 to be a Color picker instead a vector_config
	config.u_type = u_type
	add_child(config)
	size = config.u_size * Vector2(1, n_configs)
	if u_value != null or n_configs > 1:
		config.set_value(u_value)
	pass

func _on_close_requested() -> void:
	hide()
	pass # Replace with function body.

func change_value(value: Variant) -> void:
	uniform_value = value
	Ui.get_node("Canvas").material.set_shader_parameter(name, value)
	#title = name + " = " + str(value)
	pass # Replace with function body.
