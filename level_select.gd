# res://level_select.tscn -> (adjuntado al nodo raíz LevelSelect)
extends Control

# Conecta los botones desde el Inspector a estas variables
@onready var level_1_button = $VBoxContainer/Level1Button
@onready var level_2_button = $VBoxContainer/Level2Button
@onready var level_3_button = $VBoxContainer/Level3Button
@onready var level_4_button = $VBoxContainer/Level4Button
@onready var level_5_button = $VBoxContainer/Level5Button


func _ready():
	# --- 1. Conectar señales ---
	# Conectamos el clic de cada botón a una función
	# Pasamos el número del nivel como argumento extra
	level_1_button.pressed.connect(_on_level_button_pressed.bind(1))
	level_2_button.pressed.connect(_on_level_button_pressed.bind(2))
	level_3_button.pressed.connect(_on_level_button_pressed.bind(3))

	# --- 2. Desactivar botones de niveles bloqueados ---
	# Usamos la información del Singleton "GlobalData"
	
	# El Nivel 2 solo está activo si max_level_unlocked es 2 o más
	level_2_button.disabled = (GlobalData.max_level_unlocked < 2)
	
	# El Nivel 3 solo está activo si max_level_unlocked es 3 o más
	level_3_button.disabled = (GlobalData.max_level_unlocked < 3)
	
	# El Nivel 4 solo está activo si max_level_unlocked es 4 o más
	level_4_button.disabled = (GlobalData.max_level_unlocked < 4)
	
	# El Nivel 5 solo está activo si max_level_unlocked es 5 o más
	level_5_button.disabled = (GlobalData.max_level_unlocked < 5)
	
	# (El Nivel 1 siempre está activo)


# Esta *única* función maneja el clic de TODOS los botones
func _on_level_button_pressed(level_number):
	# (level_number) es 1, 2, o 3, dependiendo del botón que se presionó.
	
	# Los arrays empiezan en 0, así que restamos 1
	var scene_index = level_number - 1
	
	# Obtenemos la ruta del nivel desde nuestro Singleton
	var target_scene_path = GlobalData.level_paths[scene_index]
	
	# Cambiamos a la escena del nivel
	get_tree().call_deferred("change_scene_to_file", target_scene_path)
	
func _on_level_1_button_mouse_entered():
	# LA LÍNEA MÁGICA:
	# 1. Le decimos al botón que su pivote es el centro (la mitad de su tamaño)
	$VBoxContainer/Level1Button.pivot_offset = $VBoxContainer/Level1Button.size / 2.0

	# 2. Ahora la animación de escala usará ese pivote central
	var tween = create_tween()
	tween.tween_property($VBoxContainer/Level1Button, "scale", Vector2(1.1, 1.1), 0.1)


func _on_level_1_button_mouse_exited():
	# LA LÍNEA MÁGICA (otra vez, es importante por si el tamaño cambia)
	$VBoxContainer/Level1Button.pivot_offset = $VBoxContainer/Level1Button.size / 2.0

	# 2. La animación de vuelta a la normalidad
	var tween = create_tween()
	tween.tween_property($VBoxContainer/Level1Button, "scale", Vector2(1.0, 1.0), 0.1)

func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://main_menu.tscn")
