shader_type canvas_item;

uniform sampler2D pan_texture : source_color, repeat_enable, filter_linear;
uniform vec2 direction = vec2(1.0, 0.0);
uniform float speed = 0.1;

void fragment() {
	vec2 pan_direction = direction;
	float direction_length = length(pan_direction);

	if (direction_length > 0.0) {
		pan_direction /= direction_length;
	}

	vec2 panned_uv = UV - pan_direction * speed * TIME;
	COLOR = texture(pan_texture, panned_uv) * COLOR;
}
