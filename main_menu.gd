extends Control


func _ready() -> void:
	# En web no hay "salir": ocultamos el botón y apagamos video pesado.
	if OS.has_feature("web"):
		var q = get_node_or_null("VBoxContainer/QuitButton")
		if q:
			q.hide()
		var v = get_node_or_null("VideoStreamPlayer")
		if v:
			v.stop()
			v.hide()


func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://level_select.tscn")


func _on_quit_button_pressed() -> void:
	if OS.has_feature("web"):
		return
	get_tree().quit()

# (Asegúrate de haber conectado las señales como se describe arriba)

# Esta función se llama cuando el mouse entra al botón
# En tu script MainMenu.gd

func _on_play_button_mouse_entered():
	# LA LÍNEA MÁGICA:
	# 1. Le decimos al botón que su pivote es el centro (la mitad de su tamaño)
	$VBoxContainer/PlayButton.pivot_offset = $VBoxContainer/PlayButton.size / 2.0

	# 2. Ahora la animación de escala usará ese pivote central
	var tween = create_tween()
	tween.tween_property($VBoxContainer/PlayButton, "scale", Vector2(1.1, 1.1), 0.1)


func _on_play_button_mouse_exited():
	# LA LÍNEA MÁGICA (otra vez, es importante por si el tamaño cambia)
	$VBoxContainer/PlayButton.pivot_offset = $VBoxContainer/PlayButton.size / 2.0

	# 2. La animación de vuelta a la normalidad
	var tween = create_tween()
	tween.tween_property($VBoxContainer/PlayButton, "scale", Vector2(1.0, 1.0), 0.1)
	
func _on_quit_button_mouse_entered():
	# LA LÍNEA MÁGICA:
	# 1. Le decimos al botón que su pivote es el centro (la mitad de su tamaño)
	$VBoxContainer/QuitButton.pivot_offset = $VBoxContainer/QuitButton.size / 2.0

	# 2. Ahora la animación de escala usará ese pivote central
	var tween = create_tween()
	tween.tween_property($VBoxContainer/QuitButton, "scale", Vector2(1.1, 1.1), 0.1)


func _on_quit_button_mouse_exited():
	# LA LÍNEA MÁGICA (otra vez, es importante por si el tamaño cambia)
	$VBoxContainer/PlayButton.pivot_offset = $VBoxContainer/QuitButton.size / 2.0

	# 2. La animación de vuelta a la normalidad
	var tween = create_tween()
	tween.tween_property($VBoxContainer/QuitButton, "scale", Vector2(1.0, 1.0), 0.1)
