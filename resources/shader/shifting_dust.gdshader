shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;

uniform vec4 dust_color : source_color = vec4(0.65, 0.58, 0.45, 0.22);
uniform float coverage : hint_range(0.0, 1.0) = 0.5;
uniform float cloud_scale : hint_range(1.0, 40.0) = 8.0;
uniform float speed : hint_range(0.0, 3.0) = 0.15;
uniform vec2 drift_direction = vec2(1.0, -0.15);
uniform vec2 uv_scale = vec2(0.5, 0.5);
uniform float seed = 0.0;

float dust_random(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

float dust_noise(vec2 position) {
	vec2 cell = floor(position);
	vec2 local = fract(position);
	vec2 blend = local * local * (3.0 - 2.0 * local);
	return mix(
		mix(dust_random(cell), dust_random(cell + vec2(1.0, 0.0)), blend.x),
		mix(dust_random(cell + vec2(0.0, 1.0)), dust_random(cell + vec2(1.0)), blend.x),
		blend.y);
}

float dust_cloud(vec2 position) {
	return dust_noise(position) * 0.57
			+ dust_noise(position * 2.03 + vec2(7.1, 3.7)) * 0.28
			+ dust_noise(position * 4.07 + vec2(1.9, 8.3)) * 0.15;
}

void fragment() {
	float clock = TIME * speed;
	vec2 coordinates = UV * uv_scale * cloud_scale + vec2(seed, seed * 1.37);
	vec2 drift = drift_direction * clock;
	vec2 position = coordinates - drift;
	vec2 swirl = vec2(dust_noise(position * 0.7 + vec2(clock * 0.13, 0.0)),
			dust_noise(position * 0.7 + vec2(5.2, -clock * 0.11))) - vec2(0.5);
	float cloud = dust_cloud(position + swirl * 1.5);
	float threshold = mix(1.0, 0.0, coverage);
	float mask = smoothstep(threshold, threshold + 0.18, cloud);
	float grain = mix(0.65, 1.0, dust_noise(position * 18.0 + swirl));
	float gust = 0.75 + 0.25 * sin(clock * 0.7 + cloud * 6.283185);

	ALBEDO = dust_color.rgb;
	ROUGHNESS = 1.0;
	ALPHA = mask * grain * gust * dust_color.a;
}
