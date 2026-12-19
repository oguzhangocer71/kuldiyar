shader_type spatial;
uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec3 base_color : source_color = vec3(0.45, 0.38, 0.34);

void fragment() {
vec3 flash_color = vec3(1.0, 0.25, 0.15);
ALBEDO = mix(base_color, flash_color, hit_flash);
}
