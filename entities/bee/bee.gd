extends Area2D

enum directions { LEFT, RIGHT, UP, DOWN }

@onready var sprite = $Sprite

@export var initial_coords : Vector2i
@export var initial_facing = directions.RIGHT

var coords : Vector2i
var facing : int
var rebounded : bool
