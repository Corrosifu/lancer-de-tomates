shader_type canvas_item;
// Dessin imprimé sur du carton : une seule teinte, les contours restent sombres.

void fragment() {
	float light = dot(COLOR.rgb, vec3(0.3, 0.59, 0.11));
	COLOR.rgb = mix(vec3(0.24, 0.16, 0.08), vec3(0.93, 0.78, 0.55), smoothstep(0.05, 0.75, light));
}
