shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;

#include "res://resources/shader/wall_creature_common.gdshaderinc"

uniform vec4 stone_color : source_color = vec4(0.23, 0.21, 0.18, 0.75);
uniform float columns : hint_range(1.0, 20.0, 1.0) = 8.0;
uniform float appearance_chance : hint_range(0.0, 1.0) = 0.18;
uniform float appearance_interval : hint_range(1.0, 60.0) = 16.0;
uniform float fall_duration : hint_range(0.2, 20.0) = 2.0;
uniform float stone_size : hint_range(0.005, 0.08) = 0.025;
uniform float seed = 0.0;

void fragment() {
	float count = max(columns, 1.0);
	float column = floor(UV.x * count);
	vec2 random_values = creature_random(vec2(column + seed, seed * 1.37));
	float interval = max(appearance_interval, 0.1);
	float elapsed = TIME + random_values.y * interval;
	float cycle = floor(elapsed / interval);
	float cycle_time = mod(elapsed, interval);
	vec2 event_random = creature_random(vec2(column + seed, cycle * 17.31 + seed));
	float duration = min(max(fall_duration, 0.01), interval * 0.8);
	float progress = cycle_time / duration;
	float visible = (1.0 - step(appearance_chance, event_random.x))
			* smoothstep(0.0, 0.06, progress) * (1.0 - smoothstep(0.92, 1.0, progress));
	vec2 point = vec2(fract(UV.x * count), UV.y);
	float shape = 0.0;
	for (int stone = 0; stone < 4; stone++) {
		vec2 stone_random = creature_random(vec2(column * 7.0 + float(stone) + seed, cycle + seed));
		float center_y = mix(-0.12, 1.18, progress) - float(stone) * 0.08;
		float center_x = 0.25 + 0.5 * stone_random.x + sin(progress * 5.0 + stone_random.y * 6.283185) * 0.025;
		float radius = max(stone_size, 0.001) * mix(0.55, 1.0, stone_random.y);
		vec2 offset = vec2((point.x - center_x) / count, point.y - center_y) / radius;
		float angle = progress * mix(2.0, 6.0, stone_random.x) + stone_random.y * 6.283185;
		vec2 rotated = vec2(offset.x * cos(angle) - offset.y * sin(angle),
				offset.x * sin(angle) + offset.y * cos(angle));
		float rock = max(abs(rotated.x) * 0.9 + abs(rotated.y) * 0.38,
				abs(rotated.y) * 1.05 + abs(rotated.x) * 0.25) - 0.8;
		shape = max(shape, creature_coverage(rock));
	}
	ALBEDO = stone_color.rgb;
	ROUGHNESS = 1.0;
	ALPHA = shape * visible * stone_color.a;
}
