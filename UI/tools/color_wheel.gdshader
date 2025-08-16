shader_type canvas_item;

uniform float hue : hint_range(0.0, 1.0);

vec3 hsv2rgb(vec3 c){
	vec4 k = vec4(1.0, 2.0/3.0, 1.0/3.0, 3.0);
	vec3 p = abs(fract(c.xxx + k.xyz) * 6.0 - k.www);
	return c.z * mix(k.xxx, clamp(p - k.xxx, 0.0, 1.0), c.y);
}

void fragment() {
	COLOR.rgb = hsv2rgb(vec3(hue, UV.x, 1.0 - UV.y));
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
