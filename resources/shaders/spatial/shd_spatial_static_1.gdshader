shader_type spatial;
render_mode unshaded, blend_mix;

uniform float static_speed : hint_range(0.0, 60.0) = 10.0;
uniform float wave_speed : hint_range(0.0, 20.0) = 4.0;
uniform float wave_frequency : hint_range(0.0, 100.0) = 15.0;
uniform float wave_distortion : hint_range(0.0, 1.0) = 0.05;
uniform float alpha : hint_range(0.0, 1.0) = 1.0;
uniform float scale : hint_range(0.1, 10.0) = 1.0;

float random(vec2 uv) {
	return fract(sin(dot(uv.xy, vec2(12.9898, 78.233))) * 43758.5453123);
}

void fragment() {
	vec2 scaled_uv = UV * scale;
	float grain_time = floor(TIME * static_speed);
	float wave = sin((scaled_uv.y * wave_frequency) - (TIME * wave_speed));
	vec2 warped_uv = scaled_uv;
	
	warped_uv.x += wave * wave_distortion;
	
	float noise = random(warped_uv + vec2(grain_time, -grain_time));
	
	noise *= 0.7 + (wave * 0.3);
	noise = clamp(noise, 0.0, 1.0);
	
	ALBEDO = vec3(noise);
	ALPHA = alpha;
}
