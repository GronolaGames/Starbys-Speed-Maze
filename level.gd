extends Node2D

@export var board_area = Vector2i(0, 0)

@onready var tiles = $Tiles
@onready var entities = $Entities
@onready var button_layers = $ButtonLayers
@onready var bees = get_tree().get_nodes_in_group("Bee")
@onready var moon_bees = get_tree().get_nodes_in_group("Moon Bee")