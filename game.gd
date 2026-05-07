extends Node2D

@onready var level : Node2D = $Level
@onready var player : Area2D = level.player
@onready var tiles : Array = level.tiles
@onready var bees : Array = level.bees

var curr_level : int = 0
var levels = [
	load("res://levels/test_level.tscn"),
	load("res://levels/level1.tscn")
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for tile in tiles:
		tile.curr_type = tile.initial_type
		tile.sprite.texture = tile.textures[tile.curr_type]
		if tile.curr_type == tile.Types.START:
			player.global_position = tile.global_position
			player.coords = tile.coords
		
		for bee in bees:
			if bee.coords == tile.coords:
				bee.global_position = tile.global_position
			if bee.facing == bee.directions.LEFT:
				bee.sprite.flip_h = true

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
		for bee in bees:
			match bee.facing:
				bee.directions.LEFT:
					move_bee(Vector2i(-1, 0), bee)
				bee.directions.RIGHT:
					move_bee(Vector2i(1, 0), bee)
				bee.directions.UP:
					move_bee(Vector2i(0, -1), bee)
				bee.directions.DOWN:
					move_bee(Vector2i(0, 1), bee)
			print(bee.coords)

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
				kill_player()
			elif selected_tile.curr_type == selected_tile.Types.BUTTON:
				selected_tile.curr_type = selected_tile.Types.PATH
				disable_spikes(selected_tile.button_id)
				update_tile_sprites()
			elif selected_tile.curr_type == selected_tile.Types.END:
				curr_level += 1
				if curr_level == levels.size():
					curr_level = 0
				change_level()
			break
	
	if !tile_found:
		player.coords -= direction

# Resets the player's position to the start of the current level.
func kill_player() -> void:
	print("Kill the player!")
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

# Disables a set of spikes when a button is pressed.
func disable_spikes(button_id: int) -> void:
	for tile in tiles:
		if tile.spike_id == button_id:
			tile.curr_type = tile.Types.PATH
			update_tile_sprites()
			break

# Changes the scene to the next level.
func change_level() -> void:
	var next_level = levels[curr_level].instantiate()
	remove_child(level)
	level.queue_free()
	add_child(next_level)
	level = next_level
	player = level.player
	tiles = level.tiles
	for tile in tiles:
		tile.curr_type = tile.initial_type
		if tile.curr_type == tile.Types.START:
			player.global_position = tile.global_position
	update_tile_sprites()

# Moves the bee's position based on its direction.
func move_bee(direction : Vector2i, bee : Area2D) -> void:
	var tile_found : bool = false
	var wall_hit : bool = false
	
	bee.coords += direction
	if bee.coords > level.board_area || bee.coords < Vector2i.ZERO:
		bee.coords -= direction
		wall_hit = true
	
	if wall_hit:
		match bee.facing:
			bee.directions.LEFT:
				bee.facing = bee.directions.RIGHT
				bee.sprite.flip_h = false
				direction = Vector2i(1, 0)
			bee.directions.RIGHT:
				bee.facing = bee.directions.LEFT
				bee.sprite.flip_h = true
				direction = Vector2i(-1, 0)
			bee.directions.UP:
				bee.facing = bee.directions.DOWN
				direction = Vector2i(0, 1)
			bee.directions.DOWN:
				bee.facing = bee.directions.UP
				direction = Vector2i(0, -1)
		bee.coords += direction
	
	for tile in tiles:
		if bee.coords == tile.coords:
			tile_found = true
			bee.global_position = tile.global_position
	
	if !tile_found:
		bee.coords -= direction
	
	
