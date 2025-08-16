shader_type canvas_item;

uniform sampler2D selection_mask : filter_nearest;
uniform vec2 size;


uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

vec3 frame(vec2 screen_uv) {
	vec3 c = texture(screen_texture, screen_uv).rgb;
	float avg = (c.r + c.g + c.b) / 3.0;
	return vec3(sign(0.5 - avg) * 0.5 + 0.5 );
}

void fragment() {
	vec3 c = frame(SCREEN_UV);

	vec2 mask_pos = UV * size;
	vec2 local_pos = fract(mask_pos);

	float y = 0.0;
	//up
	y += float(local_pos.y < 0.333) * texture(selection_mask, UV + vec2(0.0, -1.0)/size).a;
	//down
	y += float(local_pos.y > 0.666) * texture(selection_mask, UV + vec2(0.0, +1.0)/size).a;
	float x = 0.0;
	//left
	x += float(local_pos.x < 0.333) * texture(selection_mask, UV + vec2(-1.0, 0.0)/size).a;
	//roight
	x += float(local_pos.x > 0.666) * texture(selection_mask, UV + vec2(+1.0, 0.0)/size).a;
	
	float scroll = UV.x + UV.y + TIME * 0.1;
	scroll = sign(sin(50.0 * scroll)) * 0.5 + 0.7;
	
	COLOR.rgb = c;
	COLOR.a *= (sign(x + y) * (1.0 - texture(selection_mask, UV).a )) * scroll;
	//COLOR = texture(selection_mask, UV);
}
