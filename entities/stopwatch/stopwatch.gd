extends Area2D

@onready var sprite : Sprite2D = $Sprite

@export var coords : Vector2i
@export var value : int = 5

var collected : bool = false
