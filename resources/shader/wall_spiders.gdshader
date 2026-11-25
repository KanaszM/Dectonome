shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;

#include "res://resources/shader/wall_creature_common.gdshaderinc"

uniform vec4 spider_color : source_color = vec4(0.08, 0.075, 0.065, 0.7);
uniform float density : hint_range(1.0, 40.0, 1.0) = 8.0;
uniform float population : hint_range(0.0, 1.0) = 0.15;
uniform float spider_size : hint_range(0.02, 0.15) = 0.06;
uniform float speed : hint_range(0.0, 3.0) = 0.22;
uniform float appearance_chance : hint_range(0.0, 1.0) = 0.2;
uniform float appearance_interval : hint_range(1.0, 60.0) = 20.0;
uniform float visible_duration : hint_range(0.1, 30.0) = 4.0;
uniform float fade_duration : hint_range(0.01, 3.0) = 0.7;
uniform vec2 uv_scale = vec2(0.5, 0.5);
uniform float seed = 0.0;

void fragment() {
	vec2 coordinates = UV * uv_scale * density;
	vec2 cell = floor(coordinates);
	vec2 random_values = creature_random(cell + vec2(seed, seed * 1.37));
	float visibility = creature_visibility(cell, random_values, seed, population, appearance_chance,
			appearance_interval, visible_duration, fade_duration);
	float clock = TIME * speed * mix(0.7, 1.3, random_values.y);
	float phase = random_values.x * 6.283185;
	float horizontal = clock + phase;
	float vertical = clock * 1.19 + phase * 2.0;
	vec2 center = vec2(0.5) + 0.22 * vec2(sin(horizontal), sin(vertical));
	vec2 forward = normalize(vec2(cos(horizontal), 1.19 * cos(vertical)) + vec2(0.0001));
	vec2 sideways = vec2(forward.y, -forward.x);
	vec2 offset = (fract(coordinates) - center) / spider_size;
	vec2 point = vec2(dot(offset, sideways), dot(offset, forward));
	float distance = (length((point - vec2(0.0, -0.22)) / vec2(0.25, 0.35)) - 1.0) * 0.25;
	distance = min(distance, length(point - vec2(0.0, 0.2)) - 0.19);
	for (int leg = 0; leg < 4; leg++) {
		float row = float(leg);
		float attachment = 0.24 - row * 0.16;
		for (int side_index = 0; side_index < 2; side_index++) {
			float side = float(side_index) * 2.0 - 1.0;
			float stride = sin(clock * 16.0 + row * 2.094395 + side * 1.570796) * 0.09;
			vec2 start = vec2(side * 0.14, attachment);
			vec2 knee = vec2(side * 0.52, attachment + 0.22 - row * 0.09 + stride);
			vec2 foot = vec2(side * 0.85, attachment + 0.14 - row * 0.12 + stride);
			distance = min(distance, creature_segment(point, start, knee) - 0.025);
			distance = min(distance, creature_segment(point, knee, foot) - 0.018);
		}
	}
	ALBEDO = spider_color.rgb;
	ROUGHNESS = 0.9;
	ALPHA = creature_coverage(distance) * visibility * spider_color.a;
}
