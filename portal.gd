extends Node2D

export(PackedScene) var enemy_scene
export var min_spawn_time := 1.0
export var max_spawn_time := 3.0

onready var spawn_timer := $Timer
onready var spawn_position := self  # Ou $Position2D se estiver usando um

func _ready():
	randomize()
	spawn_timer.wait_time = rand_range(min_spawn_time, max_spawn_time)
	spawn_timer.start()

func _on_Timer_timeout():
	var enemy = enemy_scene.instance()
	get_parent().add_child(enemy)
	enemy.global_position = spawn_position.global_position

	# Reinicia com novo tempo aleatório
	spawn_timer.wait_time = rand_range(min_spawn_time, max_spawn_time)
	spawn_timer.start()
