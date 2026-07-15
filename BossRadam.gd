extends KinematicBody2D

# === CONFIGURAÇÕES ===
export var speed := 50
export(PackedScene) var magia_scene
export var cooldown_time := 2.5
export var vida_total := 25

var velocity := Vector2.ZERO
var player: KinematicBody2D = null
var pode_atacar := true
var atacando := false
var vida_atual := vida_total

# === REFERÊNCIAS ===
onready var anim_sprite := $AnimatedSprite
onready var spawn_magia := $SpawnMagia
onready var som_tiro := $SomTiro  # <-- SOM DE TIRO ADICIONADO

func _ready():
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]
	else:
		print("Erro: nenhum jogador no grupo 'player'")
		return

	if anim_sprite:
		anim_sprite.connect("animation_finished", self, "_on_AnimatedSprite_animation_finished")

	_iniciar_ataques_periodicos()

# === PROCESSAMENTO DE MOVIMENTO ===
func _physics_process(delta):
	if not player or atacando:
		return

	var direcao = (player.global_position - global_position).normalized()
	velocity.x = direcao.x * speed
	velocity.y = 0

	move_and_slide(velocity)

	if anim_sprite:
		anim_sprite.flip_h = velocity.x < 0
		if not anim_sprite.is_playing() or anim_sprite.animation != "Andando":
			anim_sprite.play("Andando")

# === ATAQUE ===
func _iniciar_ataques_periodicos():
	ataque_loop()

func ataque_loop():
	while true:
		yield(get_tree().create_timer(cooldown_time), "timeout")
		if not is_instance_valid(player):
			continue
		atacando = true
		velocity = Vector2.ZERO
		anim_sprite.play("Poder")

func _on_AnimatedSprite_animation_finished():
	if anim_sprite.animation == "Poder":
		lancar_magia()
		atacando = false
		yield(get_tree().create_timer(0.5), "timeout")
		anim_sprite.play("Andando")

func lancar_magia():
	if magia_scene == null:
		print("Erro: magia_scene não atribuída.")
		return

	var magia = magia_scene.instance()
	get_parent().add_child(magia)

	var direcao = -1 if anim_sprite.flip_h else 1
	magia.global_position = spawn_magia.global_position
	magia.direction = direcao

	if magia.has_node("AnimatedSprite"):
		var sprite = magia.get_node("AnimatedSprite")
		sprite.flip_h = direcao < 0

	# === TOCAR SOM DE TIRO ===
	if som_tiro:
		som_tiro.stop()
		som_tiro.play()

# === RECEBER DANO ===
func take_damage(valor):
	vida_atual -= valor
	if vida_atual <= 0:
		ir_para_proxima_fase()

# === IR PARA A PRÓXIMA FASE ===
func ir_para_proxima_fase():
	print("Inimigo derrotado! Indo para a próxima fase.")
	get_tree().change_scene("res://CutScene3.tscn")
