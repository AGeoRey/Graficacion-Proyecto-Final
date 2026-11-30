class_name Estilo

static var bandas: int = 2
static var _tinta: Shader = preload("res://shaders/papel_tinta.gdshader")
static var _contorno: Shader = preload("res://shaders/contorno.gdshader")

static func material(color: Color, grosor: float = 0.024, brillo: float = 0.0, tex: Texture2D = null) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = _tinta
	mat.set_shader_parameter("color_base", color)
	mat.set_shader_parameter("brillo_emisivo", brillo)
	mat.set_shader_parameter("bandas", bandas)
	if tex != null:
		mat.set_shader_parameter("textura", tex)
	if grosor > 0.0:
		var cont := ShaderMaterial.new()
		cont.shader = _contorno
		cont.set_shader_parameter("grosor", grosor)
		mat.next_pass = cont
	return mat