shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;

#include "res://resources/shader/wall_creature_common.gdshaderinc"

uniform vec4 dust_color : source_color = vec4(0.58, 0.53, 0.45, 0.18);
uniform float columns : hint_range(1.0, 20.0, 1.0) = 6.0;
uniform float appearance_chance : hint_range(0.0, 1.0) = 0.3;
uniform float appearance_interval : hint_range(1.0, 60.0) = 12.0;
uniform float fall_duration : hint_range(0.2, 20.0) = 3.5;
uniform float plume_width : hint_range(0.03, 0.4) = 0.16;
uniform float turbulence : hint_range(0.0, 1.0) = 0.3;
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
			* smoothstep(0.0, 0.08, progress) * (1.0 - smoothstep(0.85, 1.0, progress));
	vec2 point = vec2(fract(UV.x * count), UV.y);
	float x_center = 0.5 + 0.1 * (event_random.y - 0.5);
	float alpha = 0.0;
	for (int puff = 0; puff < 4; puff++) {
		float offset = float(puff) * 0.14;
		float center_y = mix(-0.2, 1.2, progress) - offset;
		float wiggle = sin(center_y * 9.0 + event_random.y * 6.283185 + float(puff)) * turbulence * 0.1;
		vec2 ellipse = vec2((point.x - x_center - wiggle) / max(plume_width, 0.01),
				(point.y - center_y) / 0.15);
		float puff_mask = 1.0 - smoothstep(0.25, 1.0, length(ellipse));
		alpha = max(alpha, puff_mask * (1.0 - float(puff) * 0.12));
	}
	ALBEDO = dust_color.rgb;
	ROUGHNESS = 1.0;
	ALPHA = alpha * visible * dust_color.a;
}
