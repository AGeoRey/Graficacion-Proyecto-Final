shader_type spatial;

uniform sampler2D textura : source_color, hint_default_white;
uniform vec4 color_base : source_color = vec4(0.84, 0.80, 0.73, 1.0);
uniform float escala_uv = 1.0;
uniform float brillo_emisivo = 0.0;
uniform float oscurecer_borde = 0.0;
uniform int bandas = 2;

varying vec3 v_mundo;

void vertex() {
	v_mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 col = color_base.rgb * texture(textura, UV * escala_uv).rgb;
	if (oscurecer_borde > 0.5) {
		float orilla = smoothstep(9.5, 12.8, length(v_mundo.xz));
		col = mix(col, vec3(0.52, 0.49, 0.44), orilla * 0.7);
	}
	ALBEDO = col;
	ROUGHNESS = 0.94;
	EMISSION = color_base.rgb * brillo_emisivo;
}

void light() {
	float ndotl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float b = float(max(bandas, 1));
	float cuantizado = clamp(floor(ndotl * b + 0.5) / b, 0.0, 1.0);

	// Achurado diagonal en espacio de pantalla para sombras tipo plumilla 2D
	float trama = 1.0;
	if (ndotl < 0.55) {
		trama = mix(0.60, 1.0, step(0.24, fract((FRAGCOORD.x + FRAGCOORD.y) * 0.13)));
	}
	if (ndotl < 0.25) {
		trama *= mix(0.65, 1.0, step(0.24, fract((FRAGCOORD.x - FRAGCOORD.y) * 0.13)));
	}

	float base_luz = LIGHT_IS_DIRECTIONAL ? 0.15 : 0.0;
	DIFFUSE_LIGHT += max(cuantizado, base_luz) * trama * LIGHT_COLOR / PI;
}