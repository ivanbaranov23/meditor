shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

void fragment() {
	vec3 c = textureLod(screen_texture, SCREEN_UV, 0.0).rgb;
	float avg = (c.r + c.g + c.b) / 3.0;
	COLOR.rgb = vec3(sign(0.5 - avg) * 0.5 + 0.5 );
}
