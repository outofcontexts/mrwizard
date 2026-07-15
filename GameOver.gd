extends Node2D

onready var retry_sprite := $Sprite2  # Altere se seu botão tiver outro nome

func _ready():
	set_process_input(true)

func _input(event):
	if event is InputEventMouseButton and event.pressed:
		if retry_sprite.get_rect().has_point(retry_sprite.to_local(event.position)):
			get_tree().change_scene("res://Fase1.tscn")  # Altere para o caminho da sua fase
