extends Node2D

@onready var level : Node2D = $Level
@onready var player : Area2D = $Level/Entities/Player
@onready var tiles : Array = $Level/Tiles.get_children()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for tile in tiles:
		tile.sprite.texture = tile.textures[tile.type]
		if tile.type == tile.Types.START:
			player.global_position = tile.global_position
			player.coords = tile.coords

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var direction = Vector2i.ZERO
	if Input.is_action_just_pressed("move_left"):
		direction.x -= 1
	elif Input.is_action_just_pressed("move_right"):
		direction.x += 1
	elif Input.is_action_just_pressed("move_up"):
		direction.y -= 1
	elif Input.is_action_just_pressed("move_down"):
		direction.y += 1
	
	if direction != Vector2i.ZERO:
		if move_player(direction):
			pass
		else:
			print("Invalid move area!")

# Attempts to move the player in their desired direction. Returns true if the
# movement was a success, and false if it wasn't.
func move_player(direction: Vector2i) -> bool:
	var tile_found : bool = false
	
	player.coords += direction
	if player.coords > level.board_area || player.coords < Vector2i.ZERO:
		player.coords -= direction
		return false
	
	for selected_tile in tiles:
		if selected_tile.coords == player.coords && selected_tile.type != selected_tile.Types.WALL:
			player.global_position = selected_tile.global_position
			tile_found = true
			break
	
	if !tile_found:
		player.coords -= direction
		return false
	
	return true
