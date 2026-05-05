extends Area2D

enum Types { NORMAL, START, SPIKE, BUTTON, END }

@export var coords = Vector2i(0, 0)
@export var tile_type : int = Types.NORMAL
