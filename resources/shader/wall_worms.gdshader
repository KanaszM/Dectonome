shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;

#include "res://resources/shader/wall_creature_common.gdshaderinc"

uniform vec4 worm_color : source_color = vec4(0.22, 0.14, 0.11, 0.65);
uniform float density : hint_range(1.0, 40.0, 1.0) = 9.0;
uniform float population : hint_range(0.0, 1.0) = 0.2;
uniform float worm_size : hint_range(0.02, 0.15) = 0.075;
uniform float speed : hint_range(0.0, 3.0) = 0.18;
uniform float appearance_chance : hint_range(0.0, 1.0) = 0.25;
uniform float appearance_interval : hint_range(1.0, 60.0) = 16.0;
uniform float visible_duration : hint_range(0.1, 30.0) = 5.0;
uniform float fade_duration : hint_range(0.01, 3.0) = 0.8;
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
	vec2 center = vec2(0.5) + 0.2 * vec2(sin(clock + phase), sin(clock * 0.83 + phase * 2.0));
	float angle = phase + 0.35 * sin(clock * 0.7);
	vec2 forward = vec2(cos(angle), sin(angle));
	vec2 sideways = vec2(-forward.y, forward.x);
	vec2 offset = (fract(coordinates) - center) / worm_size;
	vec2 point = vec2(dot(offset, sideways), dot(offset, forward));
	float distance = 10.0;
	for (int index = 0; index < 8; index++) {
		float start_y = -1.0 + float(index) * 0.25;
		float end_y = start_y + 0.25;
		vec2 start = vec2(0.18 * sin(start_y * 3.0 - clock * 5.0), start_y);
		vec2 end = vec2(0.18 * sin(end_y * 3.0 - clock * 5.0), end_y);
		float thickness = mix(0.08, 0.18, sin((float(index) + 0.5) * 0.392699));
		distance = min(distance, creature_segment(point, start, end) - thickness);
	}
	ALBEDO = worm_color.rgb;
	ROUGHNESS = 0.9;
	ALPHA = creature_coverage(distance) * visibility * worm_color.a;
}
