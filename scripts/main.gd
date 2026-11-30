extends Node3D

func _ready() -> void:
	var mundo := Mundo.new()
	mundo.name = "Mundo"
	add_child(mundo)

	var inicio := Vector3(-7.2, mundo.obtener_altura(-7.2, 6.4) + 1.2, 6.4)

	var personaje := Personaje.new()
	personaje.name = "Personaje"
	personaje.mundo = mundo
	personaje.position = inicio
	add_child(personaje)

	var capa_hud := CanvasLayer.new()
	capa_hud.name = "CapaHUD"
	add_child(capa_hud)

	var hud := HUD.new()
	hud.name = "HUD"
	capa_hud.add_child(hud)

	var juego := Juego.new()
	juego.name = "Juego"
	add_child(juego)
	juego.iniciar(mundo, personaje, hud, inicio)
