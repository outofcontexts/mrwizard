extends Area2D

export var speed := 400
var direction := 1
export(PackedScene) var explosao_scene  # arraste aqui sua cena de explosão no editor

# Função que é chamada quando a magia colide com outro corpo


func _on_Magia_body_entered(body):
	# Ignorar colisão com o jogador
	if body.is_in_group("player"):
		return

	# Verificar se a colisão foi com o inimigo
	if body.is_in_group("inimigo"):
		if body.has_method("take_damage"):
			body.take_damage(1)  # Aplica 1 de dano ao inimigo

		# Instancia a explosão na posição do inimigo
		if explosao_scene:
			var explosao = explosao_scene.instance()
			get_parent().add_child(explosao)
			explosao.global_position = body.global_position

			# Agendar remoção da explosão após 5 segundos
			explosao.call_deferred("start_timer_to_remove")

		# Remover a magia após a colisão
		queue_free()  # Remover a magia da cena

# Função para atualizar a posição da magia
func _process(delta):
	position.x += speed * direction * delta

	# Garantir que a direção da magia está correta
	if has_node("AnimatedSprite"):
		var sprite = get_node("AnimatedSprite")
		sprite.flip_h = direction < 0
