extends Node

@onready var audio = $Audio

func _ready() -> void:
	audio.play(0.0)
	await audio.finished
	queue_free()
