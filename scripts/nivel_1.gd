extends Node2D


# Script adjuntado al nodo raíz del Nivel (al nodo "Nivel")

# Obtenemos la cámara que está activa (la del jugador)
@onready var camera = get_viewport().get_camera_2d()

# ¡IMPORTANTE!
# Cambia "Terreno" por el nombre real de tu nodo TileMap
@onready var tilemap = $TileMapLayer

func _ready():
	# Esperamos un frame para que todo esté bien cargado
	await get_tree().physics_frame
	
	# Si la cámara o el tilemap no se encontraron, avisamos y salimos
	if not camera:
		print("Error: No se encontró la cámara 2D activa.")
		return
	if not tilemap:
		print("Error: No se encontró el nodo TileMap. Revisa el nombre en el script.")
		return

	# Calculamos los límites usando el TileMap existente
	var map_rect = tilemap.get_used_rect()
	var tile_size = tilemap.tile_set.tile_size
	
	# Aplicamos los límites a la cámara
	camera.limit_left = map_rect.position.x * tile_size.x
	camera.limit_top = map_rect.position.y * tile_size.y
	camera.limit_right = map_rect.end.x * tile_size.x
	camera.limit_bottom = map_rect.end.y * tile_size.y
