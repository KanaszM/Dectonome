shader_type spatial;

uniform sampler2D tex : filter_linear;
uniform ivec2 tilling = ivec2(1, 2);
uniform vec4 modulate_color : source_color = vec4(0.075, 0.769, 0.957, 0.639);
uniform float emission_energy_multiplier : hint_range(0.0, 10.0, 0.01) = 1.0;

uniform float rotation_speed = 0.25;
uniform float movement_speed = 0.25;

uniform float max_radius : hint_range(0.0, 1.0) = 1.0;
uniform float min_radius : hint_range(0.0, 1.0) = 0.0;

uniform vec2 translation;
uniform vec2 scale = vec2(-0.5, 0.25);
uniform float rotation;

#define HALF_PI 1.57079632679
#define UV_CORNER_DISTANCE 0.70710678

mat2 rotation_matrix(float angle){
	float c = cos(angle);
	float s = sin(angle);
	return mat2(vec2(c, -s), vec2(s, c));
}

vec2 cartesian_to_polar(in vec2 pos, vec2 center){
	float radius = distance(pos, center);
	pos -= center;
	float angle = atan(pos.y, pos.x);
	return vec2(radius, angle);
}

void fragment() {
	vec2 curr_uv = (UV + translation) * scale;
	vec2 uv_center = (vec2(0.5) + translation) * scale;
	vec2 original_polar = cartesian_to_polar(curr_uv, uv_center);
	
	vec2 uv_delta = UV - vec2(0.5);
	float uv_radius_square = max(abs(uv_delta.x), abs(uv_delta.y)) / 0.5;
	float uv_radius_round = length(uv_delta) / UV_CORNER_DISTANCE;
	
	if(uv_radius_square > max_radius || uv_radius_round < min_radius) discard; 
	
	vec2 polar_uv = original_polar;
	polar_uv.x -= TIME * movement_speed;
	
	vec2 pattern_uv;
	pattern_uv.x = fract(polar_uv.x * float(tilling.y));
	pattern_uv.y = fract(polar_uv.y * float(tilling.x) / HALF_PI);
	
	mat2 rot_matrix = rotation_matrix(rotation + rotation_speed * TIME);
	vec2 rotated_uv = rot_matrix * (curr_uv - uv_center);
	float rotated_angle = atan(rotated_uv.y, rotated_uv.x);
	vec2 rotated_pattern = vec2(pattern_uv.x, fract(rotated_angle * float(tilling.x) / HALF_PI));
	vec4 color = texture(tex, rotated_pattern) * modulate_color;
	
	ALBEDO = color.rgb;
	ALPHA = color.a;
	EMISSION = color.rgb * emission_energy_multiplier;
}
