shader_type spatial;
render_mode cull_front, unshaded;

uniform vec4 color_contorno : source_color = vec4(0.11, 0.11, 0.13, 1.0);
uniform float grosor = 0.025;

void vertex() {
	vec3 dir = normalize(mix(NORMAL, normalize(VERTEX + vec3(0.0001)), 0.45));
	VERTEX += dir * grosor;
}

void fragment() {
	ALBEDO = color_contorno.rgb;
}