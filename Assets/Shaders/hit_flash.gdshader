shader_type canvas_item;

uniform vec4 hit_flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float hit_flash_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 sprite_color = texture(TEXTURE, UV);
	vec3 final_rgb = mix(sprite_color.rgb, hit_flash_color.rgb, hit_flash_amount);
	COLOR = vec4(final_rgb, sprite_color.a);
}