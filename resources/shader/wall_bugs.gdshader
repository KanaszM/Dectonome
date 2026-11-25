shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;

uniform vec4 bug_color : source_color = vec4(0.055, 0.035, 0.02, 0.95);
uniform float density : hint_range(1.0, 40.0, 1.0) = 10.0;
uniform float population : hint_range(0.0, 1.0) = 0.4;
uniform float bug_size : hint_range(0.02, 0.15) = 0.07;
uniform float speed : hint_range(0.0, 3.0) = 0.35;
uniform float appearance_chance : hint_range(0.0, 1.0) = 0.45;
uniform float appearance_interval : hint_range(1.0, 60.0) = 12.0;
uniform float visible_duration : hint_range(0.1, 30.0) = 4.0;
uniform float fade_duration : hint_range(0.01, 3.0) = 0.6;
uniform vec2 uv_scale = vec2(0.5, 0.5);
uniform float seed = 0.0;

vec2 cell_random(vec2 cell) {
	return fract(sin(vec2(dot(cell, vec2(127.1, 311.7)),
			dot(cell, vec2(269.5, 183.3)))) * 43758.5453);
}

float segment_distance(vec2 point, vec2 start, vec2 end) {
	vec2 direction = end - start;
	float along = clamp(dot(point - start, direction) / dot(direction, direction), 0.0, 1.0);
	return length(point - start - along * direction);
}

void fragment() {
	vec2 coordinates = UV * uv_scale * density;
	vec2 cell = floor(coordinates);
	vec2 random_values = cell_random(cell + vec2(seed, seed * 1.37));
	float active = 1.0 - step(population, random_values.x);
	float interval = max(appearance_interval, 0.1);
	float appearance_time = TIME + random_values.y * interval;
	float cycle = floor(appearance_time / interval);
	float cycle_time = mod(appearance_time, interval);
	vec2 appearance_random = cell_random(cell + vec2(seed, cycle * 17.31 + seed));
	float duration = min(visible_duration, interval * 0.8) * mix(0.65, 1.0, appearance_random.y);
	float fade = min(max(fade_duration, 0.001), duration * 0.5);
	float visibility = smoothstep(0.0, fade, cycle_time)
			* (1.0 - smoothstep(duration - fade, duration, cycle_time));
	active *= (1.0 - step(appearance_chance, appearance_random.x)) * visibility;
	float clock = TIME * speed * mix(0.7, 1.3, random_values.y);
	float phase = random_values.x * 6.283185;
	float horizontal_phase = clock + phase;
	float vertical_phase = clock * 1.37 + phase * 2.0;

	// Keep the full insect inside its cell so it never pops across a UV cell boundary.
	vec2 center = vec2(0.5) + 0.27 * vec2(sin(horizontal_phase), sin(vertical_phase));
	vec2 velocity = vec2(cos(horizontal_phase), 1.37 * cos(vertical_phase));
	vec2 forward = normalize(velocity + vec2(0.0001));
	vec2 sideways = vec2(forward.y, -forward.x);
	vec2 offset = (fract(coordinates) - center) / bug_size;
	vec2 point = vec2(dot(offset, sideways), dot(offset, forward));
	float distance_to_bug = (length(point / vec2(0.36, 0.63)) - 1.0) * 0.36;
	distance_to_bug = min(distance_to_bug, length(point - vec2(0.0, 0.67)) - 0.25);

	for (int leg = 0; leg < 3; leg++) {
		float row = float(leg);
		float attachment = (row - 1.0) * 0.33;
		for (int side_index = 0; side_index < 2; side_index++) {
			float side = float(side_index) * 2.0 - 1.0;
			float stride = sin(clock * 24.0 + row * 2.094395 + side * 1.570796);
			vec2 start = vec2(side * 0.22, attachment);
			vec2 knee = vec2(side * 0.58, attachment - 0.12 + stride * 0.16);
			vec2 foot = vec2(side * 0.85, attachment - 0.3 + stride * 0.27);
			distance_to_bug = min(distance_to_bug, segment_distance(point, start, knee) - 0.045);
			distance_to_bug = min(distance_to_bug, segment_distance(point, knee, foot) - 0.035);
		}
	}

	float antenna_left = segment_distance(point, vec2(-0.12, 0.8), vec2(-0.32, 1.13));
	float antenna_right = segment_distance(point, vec2(0.12, 0.8), vec2(0.32, 1.13));
	distance_to_bug = min(distance_to_bug, min(antenna_left, antenna_right) - 0.025);
	float antialiasing = clamp(fwidth(distance_to_bug), 0.01, 0.15);
	float coverage = 1.0 - smoothstep(-antialiasing, antialiasing, distance_to_bug);

	ALBEDO = bug_color.rgb;
	ROUGHNESS = 0.85;
	ALPHA = coverage * active * bug_color.a;
}
