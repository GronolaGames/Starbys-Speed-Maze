extends Node2D

@export var board_area = Vector2i(0, 0)
@export var moon_bee_cooldown : float = 0.35
@export var is_final_level : bool = false

@onready var player = $Entities/Player
@onready var entities = $Entities
@onready var tiles = $Tiles.get_children()
@onready var bees = get_tree().get_nodes_in_group("Bee")
@onready var moon_bees = get_tree().get_nodes_in_group("Moon Bee")
@onready var stopwatches = get_tree().get_nodes_in_group("Stopwatch")
