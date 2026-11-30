class_name Mundo
extends Node3D

@export var tamano_isla: float = 28.8
@export var divisiones: int = 24
@export var niveles_fractal: int = 3
@export var color_sol: Color = Color(0.98, 0.95, 0.90)
@export var rotacion_sol_grados: Vector3 = Vector3(-44.0, 38.0, 0.0)
@export var bandas_shader: int = 2

var luz_sol: DirectionalLight3D
var luz_farol: OmniLight3D
var material_terreno: ShaderMaterial
var _textura_papel: ImageTexture

func _ready() -> void:
	Estilo.bandas = bandas_shader
	_textura_papel = _crear_textura_papel()
	_crear_luces()
	_crear_terreno()
	_crear_farol()
	_crear_mar_nubes()
	_crear_bosque_fractal()

func obtener_altura(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	var pliegues := sin(x * 0.28) * cos(z * 0.25) * 0.55 + cos((x + z) * 0.19) * 0.32
	var base := 0.85 + pliegues
	if r <= 11.2:
		return base
	var t := clampf((r - 11.2) / 3.2, 0.0, 1.0)
	return lerpf(base, -1.2, t * t * (3.0 - 2.0 * t))

func _crear_luces() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.24, 0.25, 0.28)
	sky_mat.sky_horizon_color = Color(0.65, 0.62, 0.57)
	sky_mat.ground_bottom_color = Color(0.15, 0.16, 0.18)

	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.52, 0.51, 0.49)
	env.ambient_light_energy = 0.42

	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	luz_sol = DirectionalLight3D.new()
	luz_sol.light_color = color_sol
	luz_sol.light_energy = 1.15
	luz_sol.shadow_enabled = true
	luz_sol.rotation_degrees = rotacion_sol_grados
	add_child(luz_sol)

	luz_farol = OmniLight3D.new()
	luz_farol.light_color = Color(0.96, 0.80, 0.58)
	luz_farol.light_energy = 1.9
	luz_farol.omni_range = 12.0
	luz_farol.shadow_enabled = true
	luz_farol.position = Vector3(0.0, obtener_altura(0.0, -0.8) + 2.8, -0.8)
	add_child(luz_farol)

func _crear_textura_papel() -> ImageTexture:
	var tam := 64
	var img := Image.create_empty(tam, tam, false, Image.FORMAT_RGB8)
	for y in range(tam):
		for x in range(tam):
			var fibra := sin(float(y) * 0.7) * 0.04 + cos(float(x) * 0.6) * 0.03
			var ruido := fposmod(sin(float(x * 19 + y * 97)) * 43758.5453, 1.0)
			var v := clampf(0.94 + fibra - ruido * 0.09, 0.72, 1.0)
			img.set_pixel(x, y, Color(v, v * 0.98, v * 0.94))
	return ImageTexture.create_from_image(img)

func _crear_terreno() -> void:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var mitad := tamano_isla * 0.5
	var paso := tamano_isla / float(divisiones)

	for iz in range(divisiones):
		for ix in range(divisiones):
			var x0 := -mitad + float(ix) * paso
			var z0 := -mitad + float(iz) * paso
			var x1 := x0 + paso
			var z1 := z0 + paso
			if Vector2((x0 + x1) * 0.5, (z0 + z1) * 0.5).length() > 13.4:
				continue

			var p00 := Vector3(x0, obtener_altura(x0, z0), z0)
			var p10 := Vector3(x1, obtener_altura(x1, z0), z0)
			var p01 := Vector3(x0, obtener_altura(x0, z1), z1)
			var p11 := Vector3(x1, obtener_altura(x1, z1), z1)

			var u00 := Vector2(float(ix) / divisiones, float(iz) / divisiones)
			var u10 := Vector2(float(ix + 1) / divisiones, float(iz) / divisiones)
			var u01 := Vector2(float(ix) / divisiones, float(iz + 1) / divisiones)
			var u11 := Vector2(float(ix + 1) / divisiones, float(iz + 1) / divisiones)

			if (ix + iz) % 2 == 0:
				_triangulo(verts, norms, uvs, p00, p10, p11, u00, u10, u11)
				_triangulo(verts, norms, uvs, p00, p11, p01, u00, u11, u01)
			else:
				_triangulo(verts, norms, uvs, p00, p10, p01, u00, u10, u01)
				_triangulo(verts, norms, uvs, p10, p11, p01, u10, u11, u01)

	var arreglos := []
	arreglos.resize(Mesh.ARRAY_MAX)
	arreglos[Mesh.ARRAY_VERTEX] = verts
	arreglos[Mesh.ARRAY_NORMAL] = norms
	arreglos[Mesh.ARRAY_TEX_UV] = uvs

	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arreglos)

	material_terreno = Estilo.material(Color(0.84, 0.80, 0.73), 0.0, 0.0, _textura_papel)
	material_terreno.set_shader_parameter("escala_uv", 6.0)
	material_terreno.set_shader_parameter("oscurecer_borde", 1.0)

	var mi := MeshInstance3D.new()
	mi.name = "Terreno"
	mi.mesh = malla
	mi.material_override = material_terreno
	add_child(mi)
	mi.create_trimesh_collision()

func _triangulo(verts: PackedVector3Array, norms: PackedVector3Array, uvs: PackedVector2Array,
		v0: Vector3, v1: Vector3, v2: Vector3, u0: Vector2, u1: Vector2, u2: Vector2) -> void:
	var n := (v2 - v0).cross(v1 - v0).normalized()
	verts.append_array([v0, v1, v2])
	norms.append_array([n, n, n])
	uvs.append_array([u0, u1, u2])

func _crear_farol() -> void:
	var farol := Node3D.new()
	farol.position = Vector3(0.0, obtener_altura(0.0, -0.8), -0.8)
	add_child(farol)

	var mat_oscuro := Estilo.material(Color(0.18, 0.17, 0.18), 0.028)
	var mat_luz := Estilo.material(Color(0.95, 0.87, 0.70), 0.028, 0.65)

	var poste := MeshInstance3D.new()
	poste.mesh = BoxMesh.new()
	poste.mesh.size = Vector3(0.24, 2.5, 0.24)
	poste.position = Vector3(0.0, 1.2, 0.0)
	poste.material_override = mat_oscuro
	farol.add_child(poste)

	var linterna := MeshInstance3D.new()
	linterna.mesh = BoxMesh.new()
	linterna.mesh.size = Vector3(0.62, 0.72, 0.62)
	linterna.position = Vector3(0.0, 2.65, 0.0)
	linterna.material_override = mat_luz
	farol.add_child(linterna)

	var techo := MeshInstance3D.new()
	techo.mesh = PrismMesh.new()
	techo.mesh.size = Vector3(1.15, 0.48, 1.15)
	techo.position = Vector3(0.0, 3.22, 0.0)
	techo.material_override = mat_oscuro
	farol.add_child(techo)

func _crear_mar_nubes() -> void:
	var tam := 110.0
	var div := 32
	var mitad := tam * 0.5
	var paso := tam / float(div)
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var indices := PackedInt32Array()

	for iz in range(div + 1):
		for ix in range(div + 1):
			verts.append(Vector3(-mitad + ix * paso, -4.6, -mitad + iz * paso))
			norms.append(Vector3.UP)

	var fila := div + 1
	for iz in range(div):
		for ix in range(div):
			var p00 := iz * fila + ix
			indices.append_array([p00, p00 + 1, p00 + fila + 1, p00, p00 + fila + 1, p00 + fila])

	var arreglos := []
	arreglos.resize(Mesh.ARRAY_MAX)
	arreglos[Mesh.ARRAY_VERTEX] = verts
	arreglos[Mesh.ARRAY_NORMAL] = norms
	arreglos[Mesh.ARRAY_INDEX] = indices

	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arreglos)

	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/mar_nubes.gdshader")

	var nubes := MeshInstance3D.new()
	nubes.name = "MarDeNubes"
	nubes.mesh = malla
	nubes.material_override = mat
	add_child(nubes)

func _crear_bosque_fractal() -> void:
	var posiciones: Array[Vector2] = [
		Vector2(-9.2, -5.2), Vector2(-2.2, -9.6), Vector2(8.2, -6.4),
		Vector2(9.6, 2.6), Vector2(3.6, 9.2), Vector2(-9.8, 1.8)
	]
	var mat_tronco := Estilo.material(Color(0.18, 0.18, 0.20), 0.022, 0.0, _textura_papel)
	var mat_arce := Estilo.material(Color(0.58, 0.29, 0.24), 0.020)
	var mat_pino := Estilo.material(Color(0.32, 0.40, 0.35), 0.020)

	for i in range(posiciones.size()):
		var p := posiciones[i]
		var arbol := _generar_arbol(mat_tronco, mat_arce if i % 2 == 0 else mat_pino)
		arbol.position = Vector3(p.x, obtener_altura(p.x, p.y) - 0.12, p.y)
		arbol.rotation.y = float(i) * 1.05
		add_child(arbol)

func _generar_arbol(mat_tronco: Material, mat_hojas: Material) -> Node3D:
	var raiz := Node3D.new()
	var st_tronco := SurfaceTool.new()
	var st_hojas := SurfaceTool.new()
	st_tronco.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_hojas.begin(Mesh.PRIMITIVE_TRIANGLES)

	_construir_rama(st_tronco, st_hojas, Vector3.ZERO, Vector3.UP, 1.8, 0.21, niveles_fractal)
	st_tronco.generate_normals()
	st_hojas.generate_normals()

	var mi_t := MeshInstance3D.new()
	mi_t.mesh = st_tronco.commit()
	mi_t.material_override = mat_tronco
	raiz.add_child(mi_t)

	var mi_h := MeshInstance3D.new()
	mi_h.mesh = st_hojas.commit()
	mi_h.material_override = mat_hojas
	raiz.add_child(mi_h)
	return raiz

func _construir_rama(st_t: SurfaceTool, st_h: SurfaceTool, inicio: Vector3, dir: Vector3, largo: float, radio: float, nivel: int) -> void:
	var d := dir.normalized()
	var fin := inicio + d * largo
	var ref := Vector3.RIGHT if absf(d.y) > 0.9 else Vector3.UP
	var ejex := d.cross(ref).normalized()
	var ejez := d.cross(ejex).normalized()
	var r_fin := radio * 0.65

	for i in range(4):
		var a0 := TAU * float(i) / 4.0
		var a1 := TAU * float(i + 1) / 4.0
		var o0 := ejex * cos(a0) + ejez * sin(a0)
		var o1 := ejex * cos(a1) + ejez * sin(a1)
		var v0 := inicio + o0 * radio
		var v1 := inicio + o1 * radio
		var v2 := fin + o1 * r_fin
		var v3 := fin + o0 * r_fin
		for v in [v0, v3, v1, v1, v3, v2]:
			st_t.add_vertex(v)

	if nivel <= 0:
		_agregar_hoja(st_h, fin, d, 0.42)
		return

	for k in range(3):
		var ang := TAU * float(k) / 3.0 + float(nivel) * 0.65
		var eje := (ejex * cos(ang) + ejez * sin(ang)).normalized()
		_construir_rama(st_t, st_h, fin, d.rotated(eje, deg_to_rad(34.0)), largo * 0.68, r_fin, nivel - 1)

func _agregar_hoja(st: SurfaceTool, c: Vector3, dir: Vector3, tam: float) -> void:
	var arr := c + dir.normalized() * tam
	var abj := c - dir.normalized() * (tam * 0.35)
	var n := c + Vector3(0.0, 0.0, -tam * 0.65)
	var s := c + Vector3(0.0, 0.0, tam * 0.65)
	var e := c + Vector3(tam * 0.65, 0.0, 0.0)
	var o := c + Vector3(-tam * 0.65, 0.0, 0.0)
	for cara in [[arr, n, e], [arr, e, s], [arr, s, o], [arr, o, n], [abj, e, n], [abj, s, e], [abj, o, s], [abj, n, o]]:
		for v in cara:
			st.add_vertex(v)