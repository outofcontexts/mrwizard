extends KinematicBody2D

export var speed := 100
export var gravity := 900
export(PackedScene) var fumaca_scene
export var max_life := 1
var life := max_life
var direction := 1
var velocity := Vector2.ZERO
var morto := false

onready var hitbox = $Hitbox
onready var sprite = $AnimatedSprite
onready var death_sound = $DeathSound

func _ready():
	if hitbox and not hitbox.is_connected("body_entered", self, "_on_Hitbox_body_entered"):
		hitbox.connect("body_entered", self, "_on_Hitbox_body_entered")

	if sprite and not sprite.is_connected("animation_finished", self, "_on_AnimatedSprite_animation_finished"):
		sprite.connect("animation_finished", self, "_on_AnimatedSprite_animation_finished")

func _physics_process(delta):
	if morto:
		return

	velocity.y += gravity * delta
	velocity.x = speed * direction
	velocity = move_and_slide(velocity, Vector2.UP)

	if is_on_wall():
		direction *= -1

	if sprite:
		sprite.flip_h = direction < 0

func _on_Hitbox_body_entered(body):
	if morto:
		return

	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(1)
		take_damage(1)

func take_damage(dano):
	if morto:
		return

	life -= dano
	if life <= 0:
		morrer()

func morrer():
	morto = true
	velocity = Vector2.ZERO

	if sprite:
		sprite.play("morte")

	if hitbox:
		hitbox.set_deferred("monitoring", false)

	# Tocar som de morte
	if death_sound:
		death_sound.play()

	# Aumentar pontos e trocar de cena se for 20
	Global.pontos += 1
	if Global.pontos >= 20:
		get_tree().change_scene("res://CutScene.tscn")

func _on_AnimatedSprite_animation_finished():
	if sprite.animation == "morte":
		if fumaca_scene:
			var fumaca = fumaca_scene.instance()
			fumaca.global_position = global_position
			get_parent().add_child(fumaca)
		queue_free()
