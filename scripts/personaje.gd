class_name Personaje
extends CharacterBody3D

@export var velocidad_caminar: float = 6.6
@export var velocidad_correr: float = 9.8
@export var velocidad_salto: float = 8.4
@export var gravedad: float = 20.0
@export var suavizado_camara: float = 6.0
@export var offset_camara: Vector3 = Vector3(0.0, 13.5, 18.5)

var activo: bool = true
var mundo: Mundo
var pivote_modelo: Node3D
var camara: Camera3D
var anim_player: AnimationPlayer
var _anillo_suelo: MeshInstance3D

func _ready() -> void:
	_crear_colision()
	_crear_modelo()
	_crear_anillo_suelo()
	_crear_animaciones()
	_crear_camara()

func _crear_colision() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.38
	cap.height = 1.58
	col.shape = cap
	col.position = Vector3(0.0, 0.79, 0.0)
	add_child(col)

func _caja(tam: Vector3, color: Color, pos: Vector3, grosor: float = 0.024, brillo: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = tam
	mi.mesh = m
	mi.material_override = Estilo.material(color, grosor, brillo)
	mi.position = pos
	return mi

func _parte(nombre: String, pos: Vector3, padre: Node3D) -> Node3D:
	var n := Node3D.new()
	n.name = nombre
	n.position = pos
	padre.add_child(n)
	return n

func _crear_sombrero(color_paja: Color, color_borde: Color) -> Node3D:
	var nodo := Node3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pico := Vector3(0.0, 0.34, 0.0)
	for i in range(8):
		var a0 := TAU * float(i) / 8.0
		var a1 := TAU * float(i + 1) / 8.0
		var p0 := Vector3(cos(a0) * 0.66, 0.0, sin(a0) * 0.66)
		var p1 := Vector3(cos(a1) * 0.66, 0.0, sin(a1) * 0.66)
		for v in [p0, p1, pico, p1, p0, Vector3.ZERO]:
			st.add_vertex(v)
	st.generate_normals()

	var cono := MeshInstance3D.new()
	cono.mesh = st.commit()
	cono.material_override = Estilo.material(color_paja, 0.030)
	nodo.add_child(cono)

	var aro := MeshInstance3D.new()
	var toro := TorusMesh.new()
	toro.inner_radius = 0.60
	toro.outer_radius = 0.67
	aro.mesh = toro
	aro.material_override = Estilo.material(color_borde, 0.0)
	nodo.add_child(aro)
	return nodo

func _crear_espada_madera() -> Node3D:
	var espada := Node3D.new()
	var madera := Color(0.62, 0.45, 0.28)
	var guarda := Color(0.28, 0.19, 0.12)
	var mango := Color(0.16, 0.15, 0.15)

	espada.add_child(_caja(Vector3(0.06, 0.07, 0.24), mango, Vector3(0.0, 0.0, -0.02), 0.012))
	espada.add_child(_caja(Vector3(0.15, 0.15, 0.04), guarda, Vector3(0.0, 0.0, 0.11), 0.014))
	espada.add_child(_caja(Vector3(0.04, 0.08, 0.42), madera, Vector3(0.0, 0.005, 0.33), 0.013))

	var tramo2 := _parte("PuntaHoja", Vector3(0.0, 0.015, 0.54), espada)
	tramo2.rotation.x = -0.11
	tramo2.add_child(_caja(Vector3(0.036, 0.074, 0.40), madera, Vector3(0.0, 0.0, 0.20), 0.013))

	var punta := MeshInstance3D.new()
	punta.mesh = PrismMesh.new()
	punta.mesh.size = Vector3(0.034, 0.14, 0.072)
	punta.material_override = Estilo.material(madera, 0.012)
	punta.position = Vector3(0.0, 0.0, 0.46)
	punta.rotation.x = PI * 0.5
	tramo2.add_child(punta)
	return espada

func _crear_modelo() -> void:
	pivote_modelo = _parte("PivoteModelo", Vector3.ZERO, self)
	var tinta := Color(0.14, 0.15, 0.18)
	var tinta_m := Color(0.24, 0.25, 0.28)
	var terracota := Color(0.56, 0.27, 0.23)
	var lino := Color(0.75, 0.70, 0.61)

	var cuerpo := _parte("Cuerpo", Vector3(0.0, 0.90, 0.0), pivote_modelo)
	cuerpo.add_child(_caja(Vector3(0.54, 0.64, 0.36), tinta, Vector3.ZERO, 0.028))
	cuerpo.add_child(_caja(Vector3(0.58, 0.11, 0.40), terracota, Vector3(0.0, 0.26, 0.0), 0.018))
	cuerpo.add_child(_caja(Vector3(0.56, 0.10, 0.38), lino, Vector3(0.0, -0.14, 0.0), 0.016))
	cuerpo.add_child(_caja(Vector3(0.40, 0.38, 0.40), tinta, Vector3(0.0, 0.53, 0.0), 0.026))
	cuerpo.add_child(_caja(Vector3(0.08, 0.08, 0.05), Color(0.95, 0.91, 0.80), Vector3(-0.10, 0.55, 0.20), 0.0, 0.8))
	cuerpo.add_child(_caja(Vector3(0.08, 0.08, 0.05), Color(0.95, 0.91, 0.80), Vector3(0.10, 0.55, 0.20), 0.0, 0.8))

	var sombrero := _crear_sombrero(Color(0.65, 0.55, 0.41), tinta)
	sombrero.position = Vector3(0.0, 0.68, 0.0)
	cuerpo.add_child(sombrero)

	var capa := _parte("CapaPapel", Vector3(0.0, 1.15, -0.19), pivote_modelo)
	capa.add_child(_caja(Vector3(0.44, 0.56, 0.06), terracota, Vector3(0.0, -0.27, -0.02), 0.020))

	var b_izq := _parte("BrazoIzq", Vector3(-0.36, 1.14, 0.0), pivote_modelo)
	b_izq.add_child(_caja(Vector3(0.16, 0.46, 0.16), tinta_m, Vector3(0.0, -0.21, 0.0), 0.020))

	var b_der := _parte("BrazoDer", Vector3(0.36, 1.14, 0.0), pivote_modelo)
	b_der.add_child(_caja(Vector3(0.16, 0.46, 0.16), tinta_m, Vector3(0.0, -0.21, 0.0), 0.020))
	var espada := _crear_espada_madera()
	espada.position = Vector3(0.02, -0.40, 0.05)
	espada.rotation = Vector3(-0.28, 0.0, -0.08)
	b_der.add_child(espada)

	var p_izq := _parte("PiernaIzq", Vector3(-0.15, 0.58, 0.0), pivote_modelo)
	p_izq.add_child(_caja(Vector3(0.19, 0.56, 0.19), tinta, Vector3(0.0, -0.28, 0.0), 0.020))

	var p_der := _parte("PiernaDer", Vector3(0.15, 0.58, 0.0), pivote_modelo)
	p_der.add_child(_caja(Vector3(0.19, 0.56, 0.19), tinta, Vector3(0.0, -0.28, 0.0), 0.020))

func _crear_anillo_suelo() -> void:
	_anillo_suelo = MeshInstance3D.new()
	_anillo_suelo.top_level = true
	var toro := TorusMesh.new()
	toro.inner_radius = 0.42
	toro.outer_radius = 0.52
	_anillo_suelo.mesh = toro
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.12, 0.13, 0.15, 0.72)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_anillo_suelo.material_override = mat
	add_child(_anillo_suelo)

func _pista(a: Animation, ruta: String, claves: Array) -> void:
	var tr := a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(tr, NodePath(ruta))
	for c in claves:
		a.track_insert_key(tr, c[0], c[1])

func _crear_animaciones() -> void:
	anim_player = AnimationPlayer.new()
	add_child(anim_player)

	var lib := AnimationLibrary.new()
	lib.add_animation("idle", _anim_idle())
	lib.add_animation("caminar", _anim_paso(0.58, 0.56, 0.04, 0.24))
	lib.add_animation("correr", _anim_paso(0.32, 0.94, 0.20, 0.62))
	lib.add_animation("saltar", _anim_saltar())
	anim_player.add_animation_library("", lib)
	anim_player.play("idle")

func _anim_idle() -> Animation:
	var a := Animation.new()
	a.length = 1.4
	a.loop_mode = Animation.LOOP_LINEAR
	_pista(a, "PivoteModelo/Cuerpo:position", [[0.0, Vector3(0, 0.90, 0)], [0.7, Vector3(0, 0.94, 0)], [1.4, Vector3(0, 0.90, 0)]])
	_pista(a, "PivoteModelo/CapaPapel:rotation", [[0.0, Vector3(0.08, 0, 0)], [0.7, Vector3(0.20, 0, 0)], [1.4, Vector3(0.08, 0, 0)]])
	_pista(a, "PivoteModelo/BrazoDer:rotation", [[0.0, Vector3(-0.14, 0, -0.06)], [0.7, Vector3(-0.08, 0, -0.06)], [1.4, Vector3(-0.14, 0, -0.06)]])
	for p in ["PiernaIzq", "PiernaDer", "BrazoIzq", "Cuerpo"]:
		_pista(a, "PivoteModelo/%s:rotation" % p, [[0.0, Vector3.ZERO]])
	return a

func _anim_paso(dur: float, amp: float, inc: float, capa: float) -> Animation:
	var a := Animation.new()
	a.length = dur
	a.loop_mode = Animation.LOOP_LINEAR
	var m := dur * 0.5
	_pista(a, "PivoteModelo/PiernaIzq:rotation", [[0.0, Vector3(amp, 0, 0)], [m, Vector3(-amp, 0, 0)], [dur, Vector3(amp, 0, 0)]])
	_pista(a, "PivoteModelo/PiernaDer:rotation", [[0.0, Vector3(-amp, 0, 0)], [m, Vector3(amp, 0, 0)], [dur, Vector3(-amp, 0, 0)]])
	_pista(a, "PivoteModelo/BrazoIzq:rotation", [[0.0, Vector3(-amp * 0.85, 0, 0)], [m, Vector3(amp * 0.85, 0, 0)], [dur, Vector3(-amp * 0.85, 0, 0)]])
	_pista(a, "PivoteModelo/BrazoDer:rotation", [[0.0, Vector3(amp * 0.4 - 0.12, 0, -0.08)], [m, Vector3(-amp * 0.4 - 0.12, 0, -0.08)], [dur, Vector3(amp * 0.4 - 0.12, 0, -0.08)]])
	_pista(a, "PivoteModelo/Cuerpo:rotation", [[0.0, Vector3(inc, 0, 0)]])
	_pista(a, "PivoteModelo/CapaPapel:rotation", [[0.0, Vector3(capa, 0, 0)], [m, Vector3(capa + 0.24, 0, 0)], [dur, Vector3(capa, 0, 0)]])
	return a

func _anim_saltar() -> Animation:
	var a := Animation.new()
	a.length = 0.25
	_pista(a, "PivoteModelo/BrazoIzq:rotation", [[0.0, Vector3(-2.1, 0, 0)]])
	_pista(a, "PivoteModelo/BrazoDer:rotation", [[0.0, Vector3(-0.95, 0, -0.14)]])
	_pista(a, "PivoteModelo/PiernaIzq:rotation", [[0.0, Vector3(0.45, 0, 0)]])
	_pista(a, "PivoteModelo/PiernaDer:rotation", [[0.0, Vector3(-0.35, 0, 0)]])
	_pista(a, "PivoteModelo/CapaPapel:rotation", [[0.0, Vector3(0.90, 0, 0)]])
	return a

func _crear_camara() -> void:
	camara = Camera3D.new()
	camara.top_level = true
	camara.fov = 34.0
	add_child(camara)
	camara.global_position = global_position + offset_camara
	camara.look_at(global_position + Vector3(0.0, 1.0, 0.0), Vector3.UP)
	camara.current = true

func reiniciar(pos_inicial: Vector3) -> void:
	global_position = pos_inicial
	velocity = Vector3.ZERO
	activo = true
	camara.global_position = pos_inicial + offset_camara
	camara.look_at(pos_inicial + Vector3(0.0, 1.0, 0.0), Vector3.UP)
	_actualizar_anillo()

func _actualizar_anillo() -> void:
	if _anillo_suelo == null or mundo == null:
		return
	_anillo_suelo.visible = Vector2(global_position.x, global_position.z).length() <= 13.4
	if _anillo_suelo.visible:
		_anillo_suelo.global_position = Vector3(global_position.x, mundo.obtener_altura(global_position.x, global_position.z) + 0.04, global_position.z)

func _physics_process(delta: float) -> void:
	if not activo:
		velocity = Vector3.ZERO
		if anim_player.current_animation != "idle":
			anim_player.play("idle")
		_actualizar_camara(delta)
		return

	var x := float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var z := float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	var dir := Vector3(x, 0.0, z)
	if dir.length() > 0.0:
		dir = dir.normalized()

	var vel := velocidad_correr if Input.is_key_pressed(KEY_SHIFT) else velocidad_caminar
	velocity.x = dir.x * vel
	velocity.z = dir.z * vel

	if not is_on_floor():
		velocity.y -= gravedad * delta
	elif Input.is_key_pressed(KEY_SPACE):
		velocity.y = velocidad_salto

	move_and_slide()

	if dir.length() > 0.01:
		pivote_modelo.rotation.y = lerp_angle(pivote_modelo.rotation.y, atan2(dir.x, dir.z), 1.0 - exp(-12.0 * delta))

	var vh := Vector2(velocity.x, velocity.z).length()
	var anim := "saltar" if not is_on_floor() else ("correr" if vh > velocidad_caminar + 1.0 else ("caminar" if vh > 0.2 else "idle"))
	if anim_player.current_animation != anim:
		anim_player.play(anim)

	_actualizar_anillo()
	_actualizar_camara(delta)

func _actualizar_camara(delta: float) -> void:
	var factor := 1.0 - exp(-suavizado_camara * delta)
	camara.global_position = camara.global_position.lerp(global_position + offset_camara, factor)
	camara.look_at(global_position + Vector3(0.0, 1.0, 0.0), Vector3.UP)