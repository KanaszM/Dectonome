shader_type canvas_item;

const int SAMPLES = 2;
const float MIN_RADIUS = 0.0001;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;

uniform float radius : hint_range(0.0, 1.0, 0.001) = 0.5;
uniform float blur = 2.0;

uniform float wave_speed : hint_range(0.0, 10.0, 0.001) = 0.5;
uniform float wave_frequency : hint_range(1.0, 50.0, 0.001) = 10.0;
uniform float wave_amplitude : hint_range(0.0, 0.1, 0.001) = 0.007;

uniform float alpha : hint_range(0.0, 1.0) = 1.0;
uniform vec4 tint_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float tint_strength : hint_range(0.0, 1.0) = 0.0;

uniform float custom_time = -1.0;


float random_noise(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}


void fragment() {
	float current_time = custom_time >= 0.0 ? custom_time : TIME;

	vec2 screen_uv = SCREEN_UV;

	// Convert the Control UV coordinates into pixel coordinates.
	// This compensates for the Control's aspect ratio so the
	// distance calculation remains perfectly circular.
	vec2 control_size = 1.0 / fwidth(UV);
	vec2 control_position = (UV - vec2(0.5)) * control_size;

	float distance_from_center = length(control_position);

	// Radius is relative to the smallest dimension of the ColorRect.
	float control_radius = min(control_size.x, control_size.y) * radius;

	float blur_weight = smoothstep(
		0.0,
		max(control_radius, MIN_RADIUS),
		distance_from_center
	);

	vec2 wave_offset;

	wave_offset.x = sin(
		screen_uv.y * wave_frequency + current_time * wave_speed
	) * 1.5;

	wave_offset.y = cos(
		screen_uv.x * wave_frequency + current_time * wave_speed
	);

	vec2 wave_part = wave_offset * wave_amplitude * blur;

	vec4 clear_color = texture(screen_texture, screen_uv);
	vec3 blurred_accum = vec3(0.0);

	for (int i = 0; i < SAMPLES; i++) {
		float angle_step = (float(i) / float(SAMPLES)) * 6.28318;

		float noise_modifier = random_noise(
			screen_uv + vec2(
				float(i) * 0.15,
				current_time * 0.005
			)
		) * 0.5;

		float final_angle = angle_step + noise_modifier;

		vec2 noise_direction = vec2(
			cos(final_angle),
			sin(final_angle)
		);

		vec2 frosted_part = (
			noise_direction
			* SCREEN_PIXEL_SIZE
			* blur
			* 15.0
		);

		vec2 sample_offset = (
			frosted_part + wave_part
		) * blur_weight;

		blurred_accum += texture(
			screen_texture,
			screen_uv + sample_offset
		).rgb;
	}

	vec4 distorted_color = vec4(
		blurred_accum / float(SAMPLES),
		1.0
	);

	vec3 tinted_blur = mix(
		distorted_color.rgb,
		tint_color.rgb,
		tint_strength
	);

	COLOR = vec4(
		mix(clear_color.rgb, tinted_blur, blur_weight),
		alpha
	);
}
