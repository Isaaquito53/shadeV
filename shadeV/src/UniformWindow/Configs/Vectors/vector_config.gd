extends Control

# This node can exist without being the child of a uniform_window node
@onready var u_parent: Node = get_parent()
var u_size: Vector2 = Vector2(420,48)
var u_type: Variant.Type 

func set_value(value: Variant) -> void:
	# Create X and Y (for vec2, vec3 & vec4)
	var configX: Node = preload("res://src/UniformWindow/Configs/Num/num_config.tscn").instantiate()
	configX.name = "X"
	var configY: Node = preload("res://src/UniformWindow/Configs/Num/num_config.tscn").instantiate()
	configY.name = "Y"
	configY.position.y = 48
	match u_type:
		TYPE_VECTOR2, TYPE_VECTOR3, TYPE_VECTOR4:
			configX.u_type = TYPE_FLOAT
			configY.u_type = TYPE_FLOAT
		TYPE_VECTOR2I, TYPE_VECTOR3I, TYPE_VECTOR4I:
			configX.u_type = TYPE_INT
			configY.u_type = TYPE_INT
	add_child(configX)
	add_child(configY)
	if value != null:
		configX.set_value(value.x)
		configY.set_value(value.y)
	# Create Z (vec3 & vec4)
	match u_type:
		TYPE_VECTOR3, TYPE_VECTOR4, TYPE_VECTOR3I, TYPE_VECTOR4I:
			var configZ: Node = preload("res://src/UniformWindow/Configs/Num/num_config.tscn").instantiate()
			configZ.name = "Z"
			configZ.position.y = 96
			match u_type:
				TYPE_VECTOR3, TYPE_VECTOR4:
					configZ.u_type = TYPE_FLOAT
				TYPE_VECTOR3I, TYPE_VECTOR4I:
					configZ.u_type = TYPE_INT
			add_child(configZ)
			if value != null:
				configZ.set_value(value.z)
	# Create W (vec4)
	match u_type:
		TYPE_VECTOR4, TYPE_VECTOR4I:
			var configW: Node = preload("res://src/UniformWindow/Configs/Num/num_config.tscn").instantiate()
			configW.name = "W"
			configW.position.y = 144
			if u_type == TYPE_VECTOR4:
				configW.u_type = TYPE_FLOAT
			else:
				configW.u_type = TYPE_INT
			add_child(configW)
			if value != null:
				configW.set_value(value.w)
	if value != null:
		u_parent.change_value(value)
	pass
	
func change_value(value: Variant) -> void:
	var uniform_value: Variant
	match u_type:
		TYPE_VECTOR2, TYPE_VECTOR2I:
			var vec2: Vector2 = Vector2(get_node("X/HSlider").value, get_node("Y/HSlider").value)
			uniform_value = vec2
		TYPE_VECTOR3, TYPE_VECTOR3I:
			var vec3: Vector3 = Vector3(get_node("X/HSlider").value, get_node("Y/HSlider").value, get_node("Z/HSlider").value)
			uniform_value = vec3
		TYPE_VECTOR4, TYPE_VECTOR4I:
			var vec4: Vector4 = Vector4(get_node("X/HSlider").value, get_node("Y/HSlider").value, get_node("Z/HSlider").value, get_node("W/HSlider").value)
			uniform_value = vec4
	u_parent.change_value(uniform_value)
	#title = name + " = " + str(value)
	pass # Replace with function body.
