shader_type canvas_item;

uniform sampler2D eye_mask_left : filter_linear, repeat_disable;
uniform sampler2D eye_mask_right : filter_linear, repeat_disable;
uniform vec4 eye_color_left : source_color = vec4(1.0);
uniform vec4 eye_color_right : source_color = vec4(1.0);
uniform float eye_emission_left = 0.0;
uniform float eye_emission_right = 0.0;

void fragment() {
	vec4 portrait_color = COLOR;
	float left_mask = texture(eye_mask_left, UV).a;
	float right_mask = texture(eye_mask_right, UV).a;

	portrait_color.rgb = mix(
		portrait_color.rgb,
		portrait_color.rgb * eye_color_left.rgb,
		left_mask
	);
	portrait_color.rgb = mix(
		portrait_color.rgb,
		portrait_color.rgb * eye_color_right.rgb,
		right_mask
	);
	portrait_color.rgb += (
		eye_color_left.rgb * eye_emission_left * left_mask * portrait_color.a
	);
	portrait_color.rgb += (
		eye_color_right.rgb * eye_emission_right * right_mask * portrait_color.a
	);
	COLOR = portrait_color;
}
