extends Node2D

@export var board_area = Vector2i(0, 0)

@onready var player = $Entities/Player
@onready var tiles = $Tiles.get_children()
