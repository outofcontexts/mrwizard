extends Node2D

func _ready():
	start_timer_to_remove()

func start_timer_to_remove():
	yield(get_tree().create_timer(5), "timeout")
	queue_free()
