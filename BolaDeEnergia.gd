extends Area2D

export var speed := 300
var direction := 1  # Direção: 1 (direita), -1 (esquerda)

onready var timer := $Timer  # Referência ao nó Timer (certifique-se de que ele está na cena)

func _ready():
	# Adiciona a bola de energia ao grupo "energia"
	add_to_group("energia")
	
	# Verifica se o Timer existe na cena e o inicia
	if timer:
		timer.start()  #auto-destruição após tempo
	else:
		print("Erro: Timer não encontrado!")

	# Conecte o sinal "body_entered" para detectar colisão com o jogador
	connect("body_entered", self, "_on_body_entered")

func _physics_process(delta):
	position.x += speed * direction * delta

# Detecta a colisão da bola de energia com outros corpos
func _on_body_entered(body):
	if body.is_in_group("player"):  # Se colidir com o jogador
		# Aplica dano ao jogador
		body.take_damage(1)  # Chama o método take_damage() no jogador para reduzir a vida
		# Destrui a bola de energia
		queue_free()

func _on_Timer_timeout():
	# A bola de energia será destruída após 5 segundos
	queue_free()
