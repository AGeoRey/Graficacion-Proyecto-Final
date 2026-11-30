shader_type spatial;
render_mode unshaded;

uniform vec4 color_oscuro : source_color = vec4(0.16, 0.17, 0.19, 1.0);
uniform vec4 color_claro : source_color = vec4(0.34, 0.36, 0.39, 1.0);
uniform float amplitud = 0.55;
uniform float velocidad = 0.80;

varying float v_altura;

void vertex() {
	v_altura = sin(VERTEX.x * 0.22 + TIME * velocidad) * cos(VERTEX.z * 0.20 + TIME * velocidad) * amplitud;
	VERTEX.y += v_altura;
}

void fragment() {
	float nivel = clamp(v_altura * 0.8 + 0.5, 0.0, 1.0);
	float banda = floor(nivel * 3.0) / 3.0;
	ALBEDO = mix(color_oscuro.rgb, color_claro.rgb, banda);
}