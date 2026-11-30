class_name ObstaculoCurva
extends Area3D

enum TipoCurva { BEZIER, BSPLINE }

@export var tipo_curva: TipoCurva = TipoCurva.BEZIER
@export var puntos_control: Array[Vector3] = []
@export var velocidad: float = 0.24
@export var cantidad_segmentos: int = 8
@export var separacion_segmento: float = 0.042
@export var color_tinta: Color = Color(0.14, 0.14, 0.16)
@export var color_acento: Color = Color(0.62, 0.25, 0.22)

var _fase: float = 0.0
var _segmentos: Array[MeshInstance3D] = []
var _colisiones: Array[CollisionShape3D] = []

func _ready() -> void:
	_crear_cinta()
	_dibujar_curva()
	_actualizar_segmentos()

func _crear_malla_trazo() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var f := Vector3(0, 0, -0.68)
	var a := Vector3(0, 0, 0.56)
	var i := Vector3(-0.44, 0, 0)
	var d := Vector3(0.44, 0, 0)
	var arr := Vector3(0, 0.32, 0)
	var abj := Vector3(0, -0.32, 0)
	for c in [[f, arr, d], [f, d, abj], [f, abj, i], [f, i, arr], [a, d, arr], [a, abj, d], [a, i, abj], [a, arr, i]]:
		for v in c:
			st.add_vertex(v)
	st.generate_normals()
	return st.commit()

func _crear_cinta() -> void:
	var malla := _crear_malla_trazo()
	var mat_cabeza := Estilo.material(color_acento, 0.040, 0.25)
	var mat_cuerpo := Estilo.material(color_tinta, 0.034)

	for i in range(cantidad_segmentos):
		var esc := lerpf(1.0, 0.34, float(i) / float(max(cantidad_segmentos - 1, 1)))
		var mi := MeshInstance3D.new()
		mi.mesh = malla
		mi.material_override = mat_cabeza if i == 0 else mat_cuerpo
		mi.scale = Vector3.ONE * esc
		add_child(mi)
		_segmentos.append(mi)

		if i < 5:
			var col := CollisionShape3D.new()
			var forma := SphereShape3D.new()
			forma.radius = 0.44 * esc
			col.shape = forma
			add_child(col)
			_colisiones.append(col)

func _dibujar_curva() -> void:
	if puntos_control.size() < 2:
		return
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	for i in range(43):
		im.surface_add_vertex(evaluar_curva(float(i) / 42.0))
	im.surface_end()

	var linea := MeshInstance3D.new()
	linea.top_level = true
	linea.mesh = im
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color_acento
	linea.material_override = mat
	add_child(linea)

func evaluar_curva(t: float) -> Vector3:
	return evaluar_bspline(puntos_control, t) if tipo_curva == TipoCurva.BSPLINE else evaluar_bezier(puntos_control, t)

func evaluar_bezier(pts: Array[Vector3], t: float) -> Vector3:
	var trabajo := pts.duplicate()
	while trabajo.size() > 1:
		var sig: Array[Vector3] = []
		for i in range(trabajo.size() - 1):
			sig.append(trabajo[i].lerp(trabajo[i + 1], t))
		trabajo = sig
	return trabajo[0]

func evaluar_bspline(pts: Array[Vector3], t: float) -> Vector3:
	if pts.size() < 4:
		return evaluar_bezier(pts, t)
	var segs := pts.size() - 3
	var u_tot := clampf(t, 0.0, 0.9999) * float(segs)
	var s := mini(int(floor(u_tot)), segs - 1)
	var u := u_tot - float(s)
	var u2 := u * u
	var u3 := u2 * u
	return (
		pts[s] * ((-u3 + 3.0 * u2 - 3.0 * u + 1.0) / 6.0) +
		pts[s + 1] * ((3.0 * u3 - 6.0 * u2 + 4.0) / 6.0) +
		pts[s + 2] * ((-3.0 * u3 + 3.0 * u2 + 3.0 * u + 1.0) / 6.0) +
		pts[s + 3] * (u3 / 6.0)
	)

func _evaluar_fase(f: float) -> Vector3:
	var c := fposmod(f, 2.0)
	return evaluar_curva(c if c <= 1.0 else 2.0 - c)

func _actualizar_segmentos() -> void:
	if puntos_control.size() < 2:
		return
	var cabeza := _evaluar_fase(_fase)
	global_position = cabeza
	for i in range(_segmentos.size()):
		var f_seg := _fase - float(i) * separacion_segmento
		var pos := _evaluar_fase(f_seg)
		var sig := _evaluar_fase(f_seg + 0.015)
		_segmentos[i].position = pos - cabeza
		if pos.distance_squared_to(sig) > 0.00001:
			_segmentos[i].look_at(sig, Vector3.UP)
		if i < _colisiones.size():
			_colisiones[i].position = pos - cabeza

func _physics_process(delta: float) -> void:
	_fase += velocidad * delta
	_actualizar_segmentos()