extends Node2D

@onready var player : Area2D = $Level/Entities/Player
@onready var tiles : Array = $Level/Tiles.get_children()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for tile in tiles:
		if tile.tile_type == tile.Types.START:
			player.global_position = tile.global_position
			break


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
