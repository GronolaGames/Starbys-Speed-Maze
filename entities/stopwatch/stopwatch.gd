@tool
extends Area2D

@onready var sprite : Sprite2D = $Sprite

@export var coords : Vector2i
@export var value : int = 5

var collected : bool = false
var textures = [
	load("res://assets/timer.png"),
	load("res://assets/timerstrong.png"),
	load("res://assets/golden_timer.png")
]

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		if value < 7:
			sprite.texture = textures[0]
		elif value >= 7 && value < 12:
			sprite.texture = textures[1]
		else:
			sprite.texture = textures[2]
