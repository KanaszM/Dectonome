vec2 creature_random(vec2 cell) {
	return fract(sin(vec2(dot(cell, vec2(127.1, 311.7)),
			dot(cell, vec2(269.5, 183.3)))) * 43758.5453);
}

float creature_segment(vec2 point, vec2 start, vec2 end) {
	vec2 direction = end - start;
	float along = clamp(dot(point - start, direction) / max(dot(direction, direction), 0.00001), 0.0, 1.0);
	return length(point - start - along * direction);
}

float creature_visibility(vec2 cell, vec2 random_values, float seed, float population,
		float chance, float interval, float duration, float fade_time) {
	float safe_interval = max(interval, 0.1);
	float time = TIME + random_values.y * safe_interval;
	float cycle = floor(time / safe_interval);
	float elapsed = mod(time, safe_interval);
	vec2 event_random = creature_random(cell + vec2(seed, cycle * 17.31 + seed));
	float visible = min(max(duration, 0.001), safe_interval * 0.8) * mix(0.65, 1.0, event_random.y);
	float fade = min(max(fade_time, 0.001), visible * 0.5);
	return (1.0 - step(population, random_values.x)) * (1.0 - step(chance, event_random.x))
			* smoothstep(0.0, fade, elapsed) * (1.0 - smoothstep(visible - fade, visible, elapsed));
}

float creature_coverage(float distance) {
	float edge = clamp(fwidth(distance), 0.01, 0.15);
	return 1.0 - smoothstep(-edge, edge, distance);
}
