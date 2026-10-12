shader_type canvas_item;

uniform sampler2D u_text;

void vertex() {
	// Called for every vertex the material is visible on.
	//VERTEX.y += sin(TIME * 0.5+VERTEX.y)*60.0;
}

float randomNumber(vec2 st){
	return sin(st.x*3425.678+st.y*345.693)*84933.56;
}

void fragment() {
	// Called for every pixel the material is visible on.
	float r = 0.0;
	COLOR=texture(u_text, UV);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
