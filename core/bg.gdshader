shader_type canvas_item;

uniform vec4 white_replace : source_color;
uniform vec4 black_replace : source_color;

uniform float scale;

void fragment() {
	COLOR = texture(TEXTURE, UV / scale);
	COLOR = white_replace * COLOR.r + black_replace * (1.0 - COLOR.r);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
