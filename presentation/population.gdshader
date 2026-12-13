shader_type canvas_item;
render_mode unshaded;

varying vec4 shape_data;

void vertex() {
	shape_data = INSTANCE_CUSTOM;
}

void fragment() {
	float dimension = shape_data.b;
	vec2 p = (UV - vec2(0.5)) * (dimension + 8.0);
	// Le QuadMesh a ses UV verticaux inversés par rapport aux coordonnées écran.
	p.y = -p.y;
	float half_size = dimension * 0.5;
	float distance_to_shape;
	if (shape_data.r < 0.5) {
		distance_to_shape = length(p) - half_size;
	} else if (shape_data.r < 1.5) {
		distance_to_shape = max(abs(p.x), abs(p.y)) - half_size;
	} else if (shape_data.r < 2.5) {
		float half_height = dimension * 0.4330127019;
		distance_to_shape = max((1.7320508076 * abs(p.x) - p.y - half_height) * 0.5, p.y - half_height);
	} else {
		distance_to_shape = (abs(p.x) + abs(p.y) - half_size) * 0.7071067812;
	}
	if (distance_to_shape > 0.0) {
		if (shape_data.g < 0.5 || distance_to_shape > 3.0) {
			discard;
		}
		COLOR = distance_to_shape > 1.3 ? vec4(0.0, 0.0, 0.0, 1.0) : vec4(1.0);
	}
}
