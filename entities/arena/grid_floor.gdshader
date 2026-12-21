shader_type spatial;
// A simple grid so you can see how fast you move and how far away things are.
// Lines are drawn in world space, so the grid lines up across every floor tile.

uniform vec4 base_color : source_color = vec4(0.14, 0.16, 0.21, 1.0);
uniform vec4 line_color : source_color = vec4(0.22, 0.27, 0.4, 1.0);
uniform float cell_size = 2.0;
uniform float line_width = 0.05;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 cell = abs(fract(world_position.xz / cell_size + 0.5) - 0.5) * cell_size;
	float distance_to_line = min(cell.x, cell.y);
	float line = 1.0 - smoothstep(line_width, line_width + fwidth(distance_to_line) * 1.5, distance_to_line);
	ALBEDO = mix(base_color.rgb, line_color.rgb, line);
	ROUGHNESS = 0.9;
}
