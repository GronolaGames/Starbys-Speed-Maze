extends Node

@onready var audio = $Audio
var mute_jumpscare : bool = false

func _ready() -> void:
	if mute_jumpscare:
		audio.volume_db = -1000.0
	else:
		audio.volume_db = -40.0
	audio.play(0.0)
	await audio.finished
	queue_free()
