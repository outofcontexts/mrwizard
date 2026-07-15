extends KinematicBody2D

# === CONFIGURAÇÕES ===
export var speed := 200
export var jump_force := -400
export var gravity := 900
export(PackedScene) var magia_scene
export(PackedScene) var fumaca_scene  # <-- ADICIONADO

var velocity := Vector2.ZERO
var can_cast_magia := true
var cooldown_time := 0.2

var pending_magia := false  # se a magia deve ser disparada no frame 3

# === REFERÊNCIAS A NÓS ===
onready var anim_sprite := $AnimatedSprite
onready var vida := $Vida
onready var spawn_magia := $SpawnMagia
onready var hitbox := $Hitbox
onready var som_tiro := $SomTiro       # Som de tiro
onready var som_dano := $SomDano       # <-- NOVO: Som de dano

func _ready():
	add_to_group("player")
	
	if anim_sprite:
		anim_sprite.connect("frame_changed", self, "_on_AnimatedSprite_frame_changed")

	hitbox.connect("body_entered", self, "_on_Hitbox_body_entered")

func _physics_process(delta):
	# Atacar
	if Input.is_action_just_pressed("atacar"):
		iniciar_animacao_magia()

	# Movimento horizontal
	velocity.x = 0
	if Input.is_action_pressed("ui_right"):
		velocity.x += speed
	if Input.is_action_pressed("ui_left"):
		velocity.x -= speed

	# Gravidade
	velocity.y += gravity * delta

	# Pulo
	if is_on_floor() and Input.is_action_just_pressed("ui_accept"):
		velocity.y = jump_force

	# Direção e espelhamento
	if velocity.x != 0 and anim_sprite:
		anim_sprite.flip_h = velocity.x < 0
		if spawn_magia:
			spawn_magia.position.x = abs(spawn_magia.position.x) * (-1 if anim_sprite.flip_h else 1)

	# Animações
	if !pending_magia:
		if is_on_floor():
			if velocity.x != 0:
				anim_sprite.play("Andando")
			else:
				anim_sprite.play("Parado")
		else:
			anim_sprite.play("Pulando")

	# Movimento final
	velocity = move_and_slide(velocity, Vector2.UP)

func iniciar_animacao_magia():
	if not can_cast_magia:
		return
	if anim_sprite:
		anim_sprite.play("Magia")
	pending_magia = true

func _on_AnimatedSprite_frame_changed():
	if pending_magia and anim_sprite.animation == "Magia" and anim_sprite.frame == 3:
		atirar_magia()

func atirar_magia():
	if magia_scene == null:
		print("Erro: magia_scene não atribuída")
		return

	var magia = magia_scene.instance()
	get_parent().add_child(magia)

	var direcao = -1 if anim_sprite and anim_sprite.flip_h else 1
	magia.global_position = spawn_magia.global_position
	magia.direction = direcao

	# Espelha visualmente a magia
	if magia.has_node("AnimatedSprite"):
		var sprite = magia.get_node("AnimatedSprite")
		sprite.flip_h = direcao < 0

	# Toca som de tiro
	if som_tiro:
		som_tiro.play()

	pending_magia = false
	can_cast_magia = false
	yield(get_tree().create_timer(cooldown_time), "timeout")
	can_cast_magia = true

func take_damage(amount):
	vida.take_damage(amount)

	# Toca som de dano
	if som_dano:
		som_dano.play()

	if fumaca_scene:
		var fumaca = fumaca_scene.instance()
		fumaca.global_position = global_position
		get_parent().add_child(fumaca)

	anim_sprite.play("Dano")
