extends Node

signal life_changed(current_life)

var current_life := 3
var max_life := 5
var is_dead := false

func take_damage(amount):
	if is_dead:
		return
	current_life -= amount
	current_life = max(current_life, 0)
	emit_signal("life_changed", current_life)
	if current_life == 0:
		die()

func add_life(amount):
	if is_dead:
		return
	current_life = min(current_life + amount, max_life)
	emit_signal("life_changed", current_life)

func die():
	is_dead = true

	# Para a movimentação (física ou lógica)
	if get_parent().has_method("set_physics_process"):
		get_parent().set_physics_process(false)
	if get_parent().has_method("set_process"):
		get_parent().set_process(false)

	# Toca a animação "Morrendo"
	var anim_sprite = get_parent().get_node("AnimatedSprite")
	if anim_sprite:
		anim_sprite.play("Morrendo")

	# Espera 4 segundos antes de mudar de cena
	yield(get_tree().create_timer(4), "timeout")
	get_tree().change_scene("res://GameOver.tscn")
