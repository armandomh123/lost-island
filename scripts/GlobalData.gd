# res://GlobalData.gd
extends Node

# La ruta a todas tus escenas de nivel, en orden.
# Solo niveles que existen en el repo. Cuando crees nivel_2..5, añádelos aquí.
var level_paths = [
	"res://niveles/nivel_1.tscn",
	"res://niveles/boss_arena.tscn",
]

# Aquí guardamos el progreso. 
# 1 significa que solo el Nivel 1 está desbloqueado.
# 2 significa que el 1 y el 2 están desbloqueados, etc.
var max_level_unlocked = 1

# La ruta del archivo donde guardaremos el progreso
const SAVE_PATH = "user://progress.dat"

func _ready():
	load_progress()

# Función para desbloquear el siguiente nivel y guardar
func unlock_level(level_number):
	if level_number > max_level_unlocked:
		max_level_unlocked = level_number
		save_progress()
		print("¡Nivel ", level_number, " desbloqueado!")

# --- Funciones de Guardado y Carga ---

func save_progress():
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("No se pudo guardar progreso: " + str(FileAccess.get_open_error()))
		return
	file.store_var(max_level_unlocked)
	print("Progreso guardado.")

func load_progress():
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file == null:
			push_warning("No se pudo leer guardado, usando defecto.")
			max_level_unlocked = 1
			return
		max_level_unlocked = int(file.get_var())
		# Clamp por si el guardado viejo pedía niveles que ya no existen
		max_level_unlocked = clampi(max_level_unlocked, 1, level_paths.size())
		print("Progreso cargado. Máximo nivel: ", max_level_unlocked)
	else:
		print("No se encontró archivo de guardado. Empezando de nuevo.")
		max_level_unlocked = 1 # Valor por defecto si no hay guardado
