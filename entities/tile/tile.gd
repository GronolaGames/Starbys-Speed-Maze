extends Area2D

enum Types { PATH, WALL, START, SPIKE, BUTTON, END }

@export var coords = Vector2i(0, 0)
@export var type : int = Types.PATH

@onready var sprite = $TileSprite

var textures = [
	load("res://assets/tile_white.png"),
	load("res://assets/tile_black.png"),
	load("res://assets/icon.svg")
]
