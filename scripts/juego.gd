class_name Juego
extends Node3D

enum Estado { JUGANDO, GANASTE, PERDISTE }

@export var tiempo_maximo: float = 65.0

var mundo: Mundo
var personaje: Personaje
var hud: HUD
var pos_inicio_personaje: Vector3

var estado: Estado = Estado.JUGANDO
var puntaje: int = 0
var tiempo_restante: float = 65.0
var _contenedor: Node3D
var _objetos: Array[Area3D] = []

const POSICIONES_OBJETOS: Array[Vector2] = [
	Vector2(-5.4, 2.2), Vector2(-8.2, -1.6), Vector2(-4.2, -6.0), Vector2(0.8, -8.2), Vector2(5.2, -5.0),
	Vector2(8.6, -1.2), Vector2(6.4, 4.4), Vector2(1.0, 6.8), Vector2(-3.4, 8.4), Vector2(0.0, 1.8)
]

func iniciar(m: Mundo, p: Personaje, h: HUD, pos_inicio: Vector3) -> void:
	mundo = m
	personaje = p
	hud = h
	pos_inicio_personaje = pos_inicio
	_contenedor = Node3D.new()
	add_child(_contenedor)
	_crear_obstaculos()
	reiniciar_partida()

func _crear_obstaculos() -> void:
	var obs1 := ObstaculoCurva.new()
	obs1.tipo_curva = ObstaculoCurva.TipoCurva.BEZIER
	obs1.velocidad = 0.25
	obs1.color_acento = Color(0.62, 0.24, 0.21)
	obs1.puntos_control = _elevar([Vector2(-8.0, -3.5), Vector2(-2.5, -9.0), Vector2(3.5, 1.8), Vector2(8.2, -4.2)])
	obs1.body_entered.connect(_al_tocar_obstaculo)
	add_child(obs1)

	var obs2 := ObstaculoCurva.new()
	obs2.tipo_curva = ObstaculoCurva.TipoCurva.BSPLINE
	obs2.velocidad = 0.22
	obs2.color_acento = Color(0.24, 0.43, 0.46)
	obs2.puntos_control = _elevar([Vector2(-6.8, 5.2), Vector2(-1.2, 0.8), Vector2(2.8, 7.8), Vector2(8.0, 2.2), Vector2(3.5, -2.5)])
	obs2.body_entered.connect(_al_tocar_obstaculo)
	add_child(obs2)

func _elevar(pts: Array[Vector2]) -> Array[Vector3]:
	var res: Array[Vector3] = []
	for p in pts:
		res.append(Vector3(p.x, mundo.obtener_altura(p.x, p.y) + 1.15, p.y))
	return res

func _crear_malla_sello() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var arr := Vector3(0, 0.58, 0)
	var abj := Vector3(0, -0.58, 0)
	var n := Vector3(0, 0, -0.42)
	var s := Vector3(0, 0, 0.42)
	var e := Vector3(0.42, 0, 0)
	var o := Vector3(-0.42, 0, 0)
	for c in [[arr, n, e], [arr, e, s], [arr, s, o], [arr, o, n], [abj, e, n], [abj, s, e], [abj, o, s], [abj, n, o]]:
		for v in c:
			st.add_vertex(v)
	st.generate_normals()
	return st.commit()

func _generar_objetos() -> void:
	for h in _contenedor.get_children():
		h.queue_free()
	_objetos.clear()

	var malla := _crear_malla_sello()
	var mat_sello := Estilo.material(Color.from_hsv(0.11, 0.46, 0.84), 0.032, 0.28)
	var mat_aro := Estilo.material(Color(0.13, 0.14, 0.16), 0.0)
	var aro := TorusMesh.new()
	aro.inner_radius = 0.48
	aro.outer_radius = 0.56

	for p in POSICIONES_OBJETOS:
		var area := Area3D.new()
		area.position = Vector3(p.x, mundo.obtener_altura(p.x, p.y) + 0.95, p.y)

		var col := CollisionShape3D.new()
		var esf := SphereShape3D.new()
		esf.radius = 0.68
		col.shape = esf
		area.add_child(col)

		var mi := MeshInstance3D.new()
		mi.mesh = malla
		mi.material_override = mat_sello
		area.add_child(mi)

		var mi_aro := MeshInstance3D.new()
		mi_aro.mesh = aro
		mi_aro.material_override = mat_aro
		mi_aro.rotation_degrees = Vector3(68.0, 0.0, 20.0)
		area.add_child(mi_aro)

		area.body_entered.connect(_al_recoger.bind(area))
		_contenedor.add_child(area)
		_objetos.append(area)

func reiniciar_partida() -> void:
	estado = Estado.JUGANDO
	puntaje = 0
	tiempo_restante = tiempo_maximo
	_generar_objetos()
	personaje.reiniciar(pos_inicio_personaje)
	hud.actualizar_datos(puntaje, POSICIONES_OBJETOS.size(), tiempo_restante, tiempo_maximo, estado)

func _al_recoger(body: Node3D, objeto: Area3D) -> void:
	if estado != Estado.JUGANDO or body != personaje or not is_instance_valid(objeto):
		return
	_objetos.erase(objeto)
	objeto.queue_free()
	puntaje += 1
	if puntaje >= POSICIONES_OBJETOS.size():
		estado = Estado.GANASTE
		personaje.activo = false
	hud.actualizar_datos(puntaje, POSICIONES_OBJETOS.size(), tiempo_restante, tiempo_maximo, estado)

func _al_tocar_obstaculo(body: Node3D) -> void:
	if estado != Estado.JUGANDO or body != personaje:
		return
	estado = Estado.PERDISTE
	personaje.activo = false
	hud.actualizar_datos(puntaje, POSICIONES_OBJETOS.size(), tiempo_restante, tiempo_maximo, estado)

func _process(delta: float) -> void:
	for obj in _objetos:
		if is_instance_valid(obj):
			obj.rotate_y(2.1 * delta)

	if estado != Estado.JUGANDO:
		if Input.is_key_pressed(KEY_R):
			reiniciar_partida()
		return

	tiempo_restante -= delta
	if tiempo_restante <= 0.0 or personaje.global_position.y < -2.2:
		estado = Estado.PERDISTE
		personaje.activo = false
	hud.actualizar_datos(puntaje, POSICIONES_OBJETOS.size(), tiempo_restante, tiempo_maximo, estado)