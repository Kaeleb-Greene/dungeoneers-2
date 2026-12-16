shader_type canvas_item;
uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 1.0, 1);
uniform int outline_width = 1;

void fragment() {
	vec2 pixel_size = TEXTURE_PIXEL_SIZE;
	
	float surrounding_alpha = 0.0;
	
	for (int x = -4; x <= 4; x++) {
		for (int y = -4; y <= 4; y++) {
			
			if (x == 0 && y == 0)
				continue;
			
			if (abs(x) > outline_width || abs(y) > outline_width)
				continue;
			
			vec2 offset = vec2(float(x), float(y)) * pixel_size;
			
			float sample_alpha = texture(TEXTURE, UV + offset).a;
			
			surrounding_alpha = max(surrounding_alpha, sample_alpha);
		}
	}
	
	COLOR = vec4(outline_color.rgb, surrounding_alpha * outline_color.a);
}