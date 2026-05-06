extends Area2D

enum Types { PATH, WALL, START, SPIKE, BUTTON, END }

@export var coords = Vector2i(0, 0)
@export var curr_type : int = Types.PATH
@export var initial_type : int = Types.PATH
@export var button_id : int
@export var spike_id : int

@onready var sprite = $TileSprite

var textures = [
	load("res://assets/tile_white.png"),
	load("res://assets/tile_black.png"),
	load("res://assets/start_tile_placeholder.png"),
	load("res://assets/spike_placeholder.png"),
	load("res://assets/button_placeholder.png"),
	load("res://assets/end_tile_placeholder.png")
]
