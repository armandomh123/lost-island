# res://level_select.tscn -> (adjuntado al nodo raíz LevelSelect)
extends Control

@onready var level_1_button = $VBoxContainer/Level1Button
@onready var level_2_button = $VBoxContainer/Level2Button
@onready var level_3_button = $VBoxContainer/Level3Button
@onready var level_4_button = $VBoxContainer/Level4Button
@onready var level_5_button = $VBoxContainer/Level5Button


func _ready():
	# Fondo de video pesa mucho en web: lo apagamos y dejamos color sólido
	if OS.has_feature("web"):
		var v = get_node_or_null("VideoStreamPlayer")
		if v:
			v.stop()
			v.hide()

	level_1_button.pressed.connect(_on_level_button_pressed.bind(1))
	level_2_button.pressed.connect(_on_level_button_pressed.bind(2))
	level_3_button.pressed.connect(_on_level_button_pressed.bind(3))

	# Solo hay 2 niveles reales (1 y boss_arena). El resto queda como "pronto".
	level_2_button.disabled = (GlobalData.max_level_unlocked < 2)
	for b in [level_3_button, level_4_button, level_5_button]:
		b.disabled = true
		if not b.text.contains("pronto"):
			b.text += " (pronto)"


func _on_level_button_pressed(level_number):
	var scene_index = level_number - 1
	if scene_index < 0 or scene_index >= GlobalData.level_paths.size():
		push_warning("Nivel %d no existe todavía." % level_number)
		return
	var target_scene_path = GlobalData.level_paths[scene_index]
	if not ResourceLoader.exists(target_scene_path):
		push_warning("Falta escena: " + target_scene_path)
		return
	get_tree().call_deferred("change_scene_to_file", target_scene_path)

func _on_level_1_button_mouse_entered():
	$VBoxContainer/Level1Button.pivot_offset = $VBoxContainer/Level1Button.size / 2.0
	var tween = create_tween()
	tween.tween_property($VBoxContainer/Level1Button, "scale", Vector2(1.1, 1.1), 0.1)


func _on_level_1_button_mouse_exited():
	$VBoxContainer/Level1Button.pivot_offset = $VBoxContainer/Level1Button.size / 2.0
	var tween = create_tween()
	tween.tween_property($VBoxContainer/Level1Button, "scale", Vector2(1.0, 1.0), 0.1)

func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://main_menu.tscn")
