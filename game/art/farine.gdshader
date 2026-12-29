shader_type canvas_item;
// Couvre les couleurs de farine en laissant les contours sombres lisibles.

uniform float flour : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float light = max(COLOR.r, max(COLOR.g, COLOR.b));
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0, 0.99, 0.96), flour * 0.9 * smoothstep(0.17, 0.3, light));
}
