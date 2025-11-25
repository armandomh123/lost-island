extends Area2D

@export var target_portal: Area2D
# Nueva variable: Para controlar si el portal puede teletransportar en este momento
var is_active: bool = true 

# --- CONEXIÓN DE SEÑALES: Asegúrate de conectar esta función a la señal 'body_entered' ---
func _on_body_entered(body: Node2D) -> void:
	# 1. Verifica si el portal está activo Y si el cuerpo es el jugador
	if not is_active or not body.is_in_group("player"):
		return # Sale de la función si no está activo o no es el jugador

	# 2. Desactiva AMBOS portales para evitar el bucle.
	is_active = false
	if target_portal:
		target_portal.is_active = false
		
		# 3. Mueve el cuerpo del jugador al destino.
		# Es CRUCIAL añadir un offset (desplazamiento) para sacarlo físicamente del Area2D de destino.
		# Vector2.UP es (0, -1). Multiplicar por 50 lo mueve 50 píxeles hacia arriba.
		var offset_position: Vector2 = target_portal.global_position + Vector2.UP * 50 
		body.global_position = offset_position
		
		# 4. Inicia el proceso para reactivar los portales
		reactivate_portals()

# --- FUNCIÓN PARA REACTIVAR ---
func reactivate_portals() -> void:
	# Espera un tiempo (e.g., 0.5 segundos) para que el jugador se aleje.
	# 'await' pausa la ejecución de esta función hasta que el temporizador termine.
	await get_tree().create_timer(0.5).timeout
	
	# Reactiva este portal
	is_active = true
	
	# Reactiva el portal de destino
	if target_portal:
		target_portal.is_active = true
