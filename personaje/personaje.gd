extends CharacterBody2D

# =============================================================================
# VARIABLES DE MOVIMIENTO
# =============================================================================
@export var velocidad = 200.0
@export var fuerza_salto = -400.0
@export var gravedad = 980.0
@export var salud = 5
@export var salud_maxima = 5
var inmune : bool = false
var saltos_disponibles = 2

@export var factor_corte_salto = 0.5 

# --- PARÁMETROS DE PARED MEJORADOS ---
@export var velocidad_deslizamiento_pared = 80.0
@export var fuerza_salto_pared = Vector2(300.0, -350.0)
@export var tiempo_input_buffer_wall_jump = 0.15 

var esta_en_pared: bool = false
var puede_wall_jump: bool = false 
var tiempo_desde_wall_jump: float = 0.0

# =============================================================================
# ✅ NUEVO: VARIABLES PARA DASH
# =============================================================================
@export var velocidad_dash = 600.0   # Velocidad muy alta para el impulso
@export var duracion_dash = 0.2      # Cuánto tiempo dura el deslizamiento
@export var cooldown_dash = 1.0      # Tiempo de espera para volver a usarlo
var esta_dasheando = false
var puede_hacer_dash = true

# =============================================================================
# VARIABLES PARA SISTEMA DE ATAQUE
# =============================================================================
@export var daño_ataque = 10
@export var alcance_ataque = 50.0

var esta_atacando = false
var puede_atacar = true
var direccion_ataque = 1
var immunity_tween: Tween

# =============================================================================
# REFERENCIAS A NODOS
# =============================================================================
@onready var animated_sprite = $AnimatedSprite2D
@onready var collision_shape = $CollisionShape2D
@onready var sonido_golpe = $SonidoGolpe
@onready var sonido_ataque = $SonidoAtacar
@onready var sonido_salto = $SonidoSalto
@onready var area_ataque = $AreaAtaque
@onready var collision_ataque = $AreaAtaque/CollisionAtaque
@onready var barra = $CanvasLayer2/Control/VBoxContainer/HBoxContainer/TextureProgressBar

# =============================================================================
# FUNCIÓN DE INICIALIZACIÓN
# =============================================================================
func _ready():
	add_to_group("player")
	print("Personaje inicializado")
	
	area_ataque.body_entered.connect(_on_enemigo_en_rango)
	
	if barra:
		salud_maxima = salud
		barra.max_value = salud_maxima
		barra.value = salud
	else:
		print("ADVERTENCIA: Barra de vida (ProgressBar) no encontrada.")

# =============================================================================
# FUNCIÓN PRINCIPAL DE FÍSICAS
# =============================================================================
func _physics_process(delta):
	# -------------------------------------------------------------------------
	# LÓGICA DE DASH
	# -------------------------------------------------------------------------
	if esta_dasheando:
		move_and_slide()
		return
	
	if Input.is_action_just_pressed("dash") and puede_hacer_dash and not esta_atacando:
		comenzar_dash()

	# -------------------------------------------------------------------------
	# ACTUALIZAR TIMERS Y PARED
	# -------------------------------------------------------------------------
	if tiempo_desde_wall_jump > 0.0:
		tiempo_desde_wall_jump -= delta
		
	var en_pared_ahora = is_on_wall() and not is_on_floor()
	if en_pared_ahora and not esta_en_pared:
		puede_wall_jump = true
		saltos_disponibles = 2
	esta_en_pared = en_pared_ahora
	
	# -------------------------------------------------------------------------
	# GRAVEDAD
	# -------------------------------------------------------------------------
	if esta_en_pared:
		if velocity.y > 0: velocity.y = min(velocity.y, velocidad_deslizamiento_pared)
		velocity.y += gravedad * delta * 0.3
	elif not is_on_floor():
		velocity.y += gravedad * delta
	else:
		saltos_disponibles = 2
		puede_wall_jump = false
	
	# -------------------------------------------------------------------------
	# ATAQUE (Input)
	# -------------------------------------------------------------------------
	if Input.is_action_just_pressed("atacar") and puede_atacar and not esta_atacando:
		ejecutar_ataque()
		
	# -------------------------------------------------------------------------
	# MOVIMIENTO Y ROTACIÓN (Aquí está el cambio)
	# -------------------------------------------------------------------------
	var direccion = Input.get_axis("izquierda", "derecha")
	
	# ✅ NUEVO: Lógica para voltear el sprite con las teclas
	if not esta_atacando: # Opcional: Bloquea el giro si está atacando
		if direccion > 0:
			animated_sprite.flip_h = false # Derecha
			direccion_ataque = 1
		elif direccion < 0:
			animated_sprite.flip_h = true  # Izquierda
			direccion_ataque = -1
	
	# -------------------------------------------------------------------------
	# SALTOS
	# -------------------------------------------------------------------------
	if Input.is_action_just_pressed("saltar") and not esta_atacando:
		if esta_en_pared and puede_wall_jump:
			ejecutar_wall_jump()
		elif saltos_disponibles > 0:
			ejecutar_salto()
	
	if Input.is_action_just_released("saltar") and velocity.y < 0:
		velocity.y = velocity.y * factor_corte_salto
	
	# -------------------------------------------------------------------------
	# APLICAR MOVIMIENTO HORIZONTAL
	# -------------------------------------------------------------------------
	if not esta_atacando:
		var control = 1.0
		if tiempo_desde_wall_jump > 0.0:
			if sign(direccion) == -sign(velocity.x): control = 0.0
			else: control = 0.3
		
		if direccion != 0:
			velocity.x = move_toward(velocity.x, direccion * velocidad, velocidad * delta * 10 * control)
		else:
			velocity.x = move_toward(velocity.x, 0, velocidad * delta * 8)
	else:
		velocity.x = move_toward(velocity.x, 0, velocidad * delta * 2)

	move_and_slide()
	manejar_animaciones(direccion)

# =============================================================================
# ✅ NUEVO: FUNCIONES DE DASH
# =============================================================================
func comenzar_dash():
	esta_dasheando = true
	puede_hacer_dash = false
	
	# 1. Determinar dirección del dash
	var direccion_dash = Input.get_axis("izquierda", "derecha")
	
	# Si no presiona nada, usar la dirección en la que mira el sprite
	if direccion_dash == 0:
		direccion_dash = -1 if animated_sprite.flip_h else 1
	
	# 2. Aplicar velocidad (sin Y para que sea recto)
	velocity.y = 0
	velocity.x = direccion_dash * velocidad_dash
	
	# 3. Animación y efectos
	animated_sprite.play("dash")
	# Hacemos al jugador inmune mientras hace dash (opcional pero recomendado)
	activar_inmunidad(duracion_dash) 
	
	print("¡Dash iniciado!")
	
	# 4. Esperar duración del dash
	await get_tree().create_timer(duracion_dash).timeout
	
	terminar_dash()

func terminar_dash():
	esta_dasheando = false
	velocity.x = 0 # Opcional: detener al personaje al terminar el dash
	print("Dash terminado, iniciando cooldown")
	
	# 5. Esperar cooldown para volver a usarlo
	await get_tree().create_timer(cooldown_dash).timeout
	puede_hacer_dash = true
	print("Dash listo de nuevo")

# =============================================================================
# FUNCIONES DE SALTO
# =============================================================================
func ejecutar_salto():
	velocity.y = fuerza_salto
	saltos_disponibles -= 1
	
	if saltos_disponibles == 1:
		animated_sprite.play("jump")
	elif saltos_disponibles == 0:
		animated_sprite.play("doble_salto")
		
	if sonido_salto:
		sonido_salto.pitch_scale = randf_range(0.9, 1.4)
		sonido_salto.play()

func ejecutar_wall_jump():
	var normal_pared = get_wall_normal()
	var direccion_salto = -normal_pared.x
	
	velocity.x = fuerza_salto_pared.x * direccion_salto
	velocity.y = fuerza_salto_pared.y
	
	puede_wall_jump = false
	esta_en_pared = false 
	tiempo_desde_wall_jump = tiempo_input_buffer_wall_jump
	
	animated_sprite.play("wall_jump")
	if sonido_salto:
		sonido_salto.pitch_scale = randf_range(1.1, 1.3) 
		sonido_salto.play()

# =============================================================================
# FUNCIONES DE COMBATE Y SALUD
# =============================================================================

func activar_inmunidad(duracion: float):
	inmune = true
	
	if immunity_tween:
		immunity_tween.kill()

	immunity_tween = create_tween().set_loops(int(duracion * 5))
	immunity_tween.tween_property(animated_sprite, "modulate:a", 0.3, 0.1)
	immunity_tween.tween_property(animated_sprite, "modulate:a", 1.0, 0.1)

	await get_tree().create_timer(duracion).timeout
	
	inmune = false
	if is_instance_valid(immunity_tween):
		animated_sprite.modulate = Color.WHITE

func recibir_daño(cantidad_daño: int):
	if inmune:
		return
	
	salud -= cantidad_daño
	velocity.y = -200 
	
	if barra:
		barra.value = salud
	
	if sonido_golpe:
		sonido_golpe.play()
	
	activar_inmunidad(1.0)

	if salud <= 0:
		morir()

func curar(cantidad: int):
	salud = min(salud + cantidad, salud_maxima)
	if barra:
		barra.value = salud

func morir():
	print("El personaje ha muerto")
	if immunity_tween:
		immunity_tween.kill()
	animated_sprite.modulate = Color.WHITE
	set_physics_process(false)

	if animated_sprite.sprite_frames.has_animation("morir"):
		animated_sprite.play("morir")
		await animated_sprite.animation_finished 

# =============================================================================
# FUNCIONES DE ATAQUE
# =============================================================================

func ejecutar_ataque():
	esta_atacando = true
	puede_atacar = false
	animated_sprite.play("atacar")
	
	if sonido_ataque:
		sonido_ataque.play() 
	
	area_ataque.position.x = alcance_ataque * direccion_ataque
	
	await get_tree().create_timer(0.3).timeout
	terminar_ataque()

func terminar_ataque():
	esta_atacando = false
	await get_tree().create_timer(0.2).timeout
	puede_atacar = true

func _on_enemigo_en_rango(body):
	if esta_atacando and body.has_method("recibir_daño"):
		body.recibir_daño(daño_ataque)

# =============================================================================
# FUNCIÓN DE ANIMACIONES
# =============================================================================
func manejar_animaciones(direccion):
	# ✅ NUEVO: Prioridad a la animación de dash
	if esta_dasheando:
		return
		
	if esta_atacando:
		return
		
	if esta_en_pared:
		animated_sprite.play("wall_slide")
		return
	
	if is_on_floor():
		if direccion != 0:
			animated_sprite.play("run")
		else:
			animated_sprite.play("idle")
	else:
		if velocity.y > 0:
			animated_sprite.play("fall")
