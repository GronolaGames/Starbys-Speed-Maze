extends Node

@onready var audio = $Audio
var mute_jumpscare : bool = false
var volume : float = -10.0

func _ready() -> void:
	if mute_jumpscare:
		audio.volume_db = -1000.0
	audio.volume_db = volume
	print(volume)
	audio.play()
	await audio.finished
	queue_free()
