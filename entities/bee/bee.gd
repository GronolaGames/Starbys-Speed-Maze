extends Area2D

enum types { HORIZONTAL, VERTICAL }
enum directions { LEFT, RIGHT, UP, DOWN }

@onready var sprite = $Sprite

@export var coords : Vector2i
@export var type = types.HORIZONTAL
@export var facing = directions.RIGHT
