extends CharacterBody2D

@export var velocidad = 100.0
@export var daño = 1
var objetivo = null

func _physics_process(delta):
	if objetivo:
		var direccion = global_position.direction_to(objetivo.global_position)
		velocity = direccion * velocidad
		
		# Mirar al jugador
		if direccion.x < 0:
			$AnimatedSprite2D.flip_h = false 
		elif direccion.x > 0:
			$AnimatedSprite2D.flip_h = true
			
		move_and_slide()

# 1. Detección de persecución (Tu area grande)
func _on_area_deteccion_body_entered(body):
	if body.is_in_group("player"):
		objetivo = body

func _on_area_deteccion_body_exited(body):
	if body == objetivo:
		objetivo = null
		velocity = Vector2.ZERO

# 2. NUEVO: Detección de DAÑO (Tu nueva AreaDaño pequeña)
# Esta función se crea al conectar la señal del AreaDaño
func _on_area_dano_body_entered(body):
	print("ALGO tocó el área de daño: ", body.name) # <--- Chivato 1
	
	if body.is_in_group("player"):
		print("¡Confirmado! Es el jugador.") # <--- Chivato 2
		
		if body.has_method("recibir_daño"):
			print("Intentando hacer daño...") # <--- Chivato 3
			body.recibir_daño(daño)
		else:
			print("ERROR: El jugador no tiene la función recibir_daño")
	else:
		print("Lo que tocó no es el jugador. Grupos detectados: ", body.get_groups())
