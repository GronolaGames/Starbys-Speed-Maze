extends Node2D

@onready var level : Node2D = $LevelData
@onready var player : Area2D = $LevelData/Entities/Player
@onready var tiles : Array = $LevelData/Tiles.get_children()

@export var next_level : PackedScene

var curr_level : int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for tile in tiles:
		tile.curr_type = tile.initial_type
		tile.sprite.texture = tile.textures[tile.curr_type]
		if tile.curr_type == tile.Types.START:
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
		move_player(direction)

# Attempts to move the player in their desired direction.
func move_player(direction: Vector2i) -> void:
	var tile_found : bool = false
	
	player.coords += direction
	if player.coords > level.board_area || player.coords < Vector2i.ZERO:
		player.coords -= direction
	
	for selected_tile in tiles:
		if selected_tile.coords == player.coords && selected_tile.curr_type != selected_tile.Types.WALL:
			player.global_position = selected_tile.global_position
			tile_found = true
			if selected_tile.curr_type == selected_tile.Types.SPIKE:
				reset_player()
			elif selected_tile.curr_type == selected_tile.Types.BUTTON:
				selected_tile.curr_type = selected_tile.Types.PATH
				disable_spikes(selected_tile.button_id)
				update_tile_sprites()
			elif selected_tile.curr_type == selected_tile.Types.END:
				change_level()
			break
	
	if !tile_found:
		player.coords -= direction

# Resets the player's position to the start of the current level.
func reset_player() -> void:
	for tile in tiles:
		tile.curr_type = tile.initial_type
		if tile.curr_type == tile.Types.START:
			player.global_position = tile.global_position
			player.coords = tile.coords
	update_tile_sprites()

# Updates tile sprites in the event of a type change.
func update_tile_sprites() -> void:
	for tile in tiles:
		tile.sprite.texture = tile.textures[tile.curr_type]

# Disables the spikes for the specified id.
func disable_spikes(button_id: int) -> void:
	for tile in tiles:
		if tile.spike_id == button_id:
			tile.curr_type = tile.Types.PATH
			update_tile_sprites()
			break

func change_level() -> void:
	curr_level += 1
	get_tree().change_scene_to_packed(next_level)
	print(player.coords)
