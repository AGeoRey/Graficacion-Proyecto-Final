class_name HUD
extends Control

@export var posicion_hud: Vector2 = Vector2(26.0, 26.0)

var puntaje: int = 0
var total_objetos: int = 10
var tiempo_restante: float = 65.0
var tiempo_maximo: float = 65.0
var estado: int = 0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func actualizar_datos(p: int, total: int, t: float, t_max: float, est: int) -> void:
	puntaje = p
	total_objetos = total
	tiempo_restante = maxf(t, 0.0)
	tiempo_maximo = maxf(t_max, 0.01)
	estado = est
	queue_redraw()

func _draw() -> void:
	var fuente := ThemeDB.fallback_font
	var vp := get_viewport_rect().size
	var papel := Color.from_hsv(0.11, 0.11, 0.89, 0.94)
	var tinta := Color.from_hsv(0.60, 0.10, 0.14, 1.0)
	var laton := Color.from_hsv(0.11, 0.48, 0.78, 1.0)

	# Marco fino de estampa
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_rect(Rect2(Vector2(10, 10), vp - Vector2(20, 20)), Color.from_hsv(0.60, 0.10, 0.14, 0.55), false, 2.0)

	# Panel principal transformado por matriz 2D
	draw_set_transform_matrix(Transform2D(0.0, posicion_hud))
	draw_rect(Rect2(0, 0, 320, 84), papel, true)
	draw_rect(Rect2(0, 0, 320, 84), tinta, false, 2.5)

	var icono := PackedVector2Array([Vector2(24, 15), Vector2(35, 26), Vector2(24, 37), Vector2(13, 26)])
	draw_polygon(icono, PackedColorArray([laton]))
	draw_string(fuente, Vector2(46, 33), "Sellos: %d / %d" % [puntaje, total_objetos], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, tinta)

	var frac := clampf(tiempo_restante / tiempo_maximo, 0.0, 1.0)
	var color_tiempo := Color.from_hsv(lerpf(0.01, 0.36, frac), 0.48, 0.58)
	draw_line(Vector2(16, 48), Vector2(304, 48), tinta, 1.5)
	draw_rect(Rect2(16, 58, 186.0 * frac, 12), color_tiempo, true)
	draw_rect(Rect2(16, 58, 186, 12), tinta, false, 1.5)
	draw_string(fuente, Vector2(212, 69), "Tinta: %.1fs" % tiempo_restante, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, tinta)

	draw_set_transform_matrix(Transform2D.IDENTITY)
	if estado != 0:
		draw_rect(Rect2(Vector2.ZERO, vp), Color.from_hsv(0.60, 0.10, 0.10, 0.62), true)
		var caja := Rect2(vp * 0.5 - Vector2(215, 90), Vector2(430, 180))
		var acento := Color.from_hsv(0.36 if estado == 1 else 0.01, 0.48, 0.56)
		draw_rect(caja, papel, true)
		draw_rect(caja, tinta, false, 3.0)
		var titulo := "GANASTE" if estado == 1 else "PERDISTE"
		var detalle := "Reuniste los %d sellos en %.1fs" % [total_objetos, tiempo_maximo - tiempo_restante] if estado == 1 else "Te alcanzo una cinta, caiste o se agoto el tiempo"
		draw_string(fuente, caja.position + Vector2(15, 60), titulo, HORIZONTAL_ALIGNMENT_CENTER, 400.0, 34, acento)
		draw_string(fuente, caja.position + Vector2(15, 102), detalle, HORIZONTAL_ALIGNMENT_CENTER, 400.0, 14, tinta)
		draw_string(fuente, caja.position + Vector2(15, 146), "Presiona R para jugar de nuevo", HORIZONTAL_ALIGNMENT_CENTER, 400.0, 16, tinta)