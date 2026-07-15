extends CanvasLayer

onready var lives_label := $LivesLabel

func _ready():
	var vida = get_node("../Player/Vida")
	if vida:
		vida.connect("life_changed", self, "_on_life_changed")
		_on_life_changed(vida.current_life)
	else:
		print("Erro: Vida não encontrada")

func _on_life_changed(current):
	lives_label.text = ": %d" % current
