# =============================================================================
# SCRIPT DEL ENEMIGO (flying_demon.gd)
# =============================================================================
extends CharacterBody2D

# =============================================================================
# VARIABLES DE MOVIMIENTO Y ESTADO
# =============================================================================
@export var velocidad = 50.0
@export var distancia_patrulla = 100.0 # Cuánto se mueve a cada lado
@export var salud = 3

var punto_inicio: Vector2
var direccion_patrulla = 1.0
var esta_muerto = false

# =============================================================================
# REFERENCIAS A NODOS
# =============================================================================
@onready var animated_sprite = $AnimatedSprite2D
@onready var collision_shape = $CollisionShape2D
@onready var area_stomp = $AreaStomp

# =============================================================================
# FUNCIÓN DE INICIALIZACIÓN
# =============================================================================
func _ready():
	# Guarda la posición inicial para la patrulla
	punto_inicio = global_position

# =============================================================================
# FUNCIÓN PRINCIPAL DE FÍSICAS
# =============================================================================
func _physics_process(delta):
	# No hacer nada si está muerto
	if esta_muerto:
		return
		
	# 1. Animación de vuelo
	# (No interrumpe la animación "hurt" si se está reproduciendo)
	if animated_sprite.animation != "hurt":
		animated_sprite.play("flying")

	# 2. Movimiento de patrulla
	velocity.x = velocidad * direccion_patrulla
	
	# 3. Voltear el nodo completo (sprite + hitboxes)
	# (Asumiendo que el sprite original mira a la izquierda)
	if direccion_patrulla > 0:
		# Moviéndose a la derecha, voltear el nodo (escala -1)
		scale.x = -1
	elif direccion_patrulla < 0:
		# Moviéndose a la izquierda, poner el nodo normal (escala 1)
		scale.x = 1
	
	# 4. Lógica de cambio de dirección
	if global_position.x > punto_inicio.x + distancia_patrulla:
		direccion_patrulla = -1.0
	elif global_position.x < punto_inicio.x - distancia_patrulla:
		direccion_patrulla = 1.0
		
	move_and_slide()

# =============================================================================
# ¡¡AQUÍ ESTÁ LA LÓGICA DEL "PISOTÓN"!!
# =============================================================================
# Esta función se conectó desde la señal 'body_entered' del AreaStomp
func _on_area_stomp_body_entered(body):
	# Si el cuerpo que entra no es el jugador O si el enemigo ya está muerto, no hacer nada.
	if (not body.is_in_group("player")) or esta_muerto:
		return

	# Comprobar si el jugador está CAYENDO (velocity.y > 0)
	if body.velocity.y > 0:
		
		# ¡Éxito! El jugador lo pisó.
		
		# 1. Hacer que el jugador rebote
		#    Usamos la propia variable 'fuerza_salto' del jugador 
		#    para darle un impulso hacia arriba (un 70% del salto normal).
		body.velocity.y = body.fuerza_salto * 0.7 
		
		# 2. Hacer daño al enemigo
		#    Llamamos a nuestra propia función de recibir daño
		recibir_daño(1)


# =============================================================================
# FUNCIONES DE COMBATE Y SALUD
# =============================================================================

# Esta función puede ser llamada por el "pisotón" (arriba)
# O por el ataque de espada de tu jugador (como en personaje.gd )
func recibir_daño(cantidad: int):
	if esta_muerto:
		return

	salud -= cantidad
	animated_sprite.play("hurt") # Reproducir animación de daño
	
	print("Enemigo golpeado. Salud restante: ", salud)

	if salud <= 0:
		morir()

func morir():
	if esta_muerto:
		return
		
	print("Enemigo ha muerto")
	esta_muerto = true
	
	# 1. Detener todo movimiento
	set_physics_process(false)
	velocity = Vector2.ZERO
	
	# 2. Desactivar COLISIONES
	collision_shape.set_deferred("disabled", true)
	area_stomp.get_node("CollisionShape2D").set_deferred("disabled", true)
	
	# 3. Reproducir animación de muerte
	animated_sprite.play("death")
	
	# 4. Esperar a que termine la animación y eliminar al enemigo
	await animated_sprite.animation_finished
	queue_free()
