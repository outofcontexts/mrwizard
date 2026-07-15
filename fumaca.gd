extends Node2D 


func _ready():
	if $AnimatedSprite:
		$AnimatedSprite.connect("animation_finished", self, "_on_animation_finished")
		$AnimatedSprite.play("default")  # ou o nome da animação de fumaça

func _on_animation_finished():
	queue_free()


func _on_AnimatedSprite_animation_finished():
	pass # Replace with function body.
