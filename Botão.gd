extends Sprite

func _ready():
	set_process_input(true)

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
		if get_rect().has_point(to_local(event.position)):
			print("Botão PLAY clicado!")
			get_tree().change_scene("res://CutSceneInicial.tscn") 
