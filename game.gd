extends Node2D

@onready var level : Node2D = $Level
@onready var seconds_timer : Timer = $SecondsTimer
@onready var moon_bee_timer : Timer = $MoonBeeTimer
@onready var timer_label = $UI/HUD/TimeLeft
@onready var player : Area2D = $Player
@onready var tiles : TileMapLayer = level.tiles
@onready var button_layers : Node2D = $Level/ButtonLayers
@onready var bees : Array = level.bees
@onready var moon_bees : Array = level.moon_bees
@onready var entities : Node2D

var player_moved : bool
var time_left : int = 25
var can_move : bool = true
var curr_level : int = 0
var levels = [
	load("res://levels/test_level.tscn"),
	load("res://levels/level1.tscn")
]
var toggled_layers = []

const MOON_BEE_COOLDOWN = 0.25

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_level()
	timer_label.text = str(time_left)
	seconds_timer.start(1)
	moon_bee_timer.start(MOON_BEE_COOLDOWN)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var direction = Vector2i.ZERO
	player_moved = false
	if can_move:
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
		if player_moved:
			for bee in bees:
				if !bee.rebounded:
					pass
					# move_bee(bee)

	for entity: Area2D in entities.get_children():
		if player.overlaps_area(entity):
			var entity_groups = entity.get_groups()
			if "Lethal" in entity_groups:
				kill_player()
				return
			elif "Stopwatch" in entity_groups:
				entity.sprite.visible = false
				entity.process_mode = Node.PROCESS_MODE_DISABLED
				for second in entity.value:
					time_left += 1
					timer_label.text = str(time_left)
					await get_tree().create_timer(0.05).timeout
				
	for button_layer: Node2D in button_layers.get_children():
		for button_layer_entity: Area2D in button_layer.get_children():
			if player.overlaps_area(button_layer_entity):
				var entity_groups = button_layer_entity.get_groups()
				if "Lethal" in entity_groups:
					kill_player()
					return
				elif "Button" in entity_groups:
					var layer = button_layer_entity.get_parent()
					if layer not in toggled_layers:
						toggle_layer(layer)
						toggled_layers.append(layer)

func load_level() -> void:
	tiles = await level.tiles
	print(level.entities)
	entities = await level.entities
	bees = await level.bees
	moon_bees = await level.moon_bees
	button_layers = await level.button_layers
	var found_start = false
	for tile in tiles.get_used_cells():
		var tile_type = tiles.get_cell_tile_data(tile).get_custom_data("TileType")
		print(tile_type)
		if tile_type == "Start":
			player.global_position = tiles.map_to_local(tile)
			player.coords = tile
			print("Global position: %s, expected position: %s" % [player.global_position, tiles.map_to_local(tile)])
			print("Player coordinates: %s, expected coordinates: %s" % [player.coords, tile])
			print(tile)
			found_start = true
		
		for layer in button_layers.get_children():
			snap_entities(layer.get_children())

		snap_entities(entities.get_children())

		# for bee in bees:
		# 	bee.coords = bee.initial_coords
		# 	bee.facing = bee.initial_facing
		# 	if bee.coords == tile.coords:
		# 		bee.global_position = tile.global_position
		# 	if bee.facing == bee.directions.LEFT:
		# 		bee.sprite.flip_h = true
		
		# for moon_bee in moon_bees:
		# 	moon_bee.coords = moon_bee.initial_coords
		# 	moon_bee.facing = moon_bee.initial_facing
		# 	if moon_bee.coords == tile.coords:
		# 		moon_bee.global_position = tile.global_position
		# 	if moon_bee.facing == moon_bee.directions.LEFT:
		# 		moon_bee.sprite.flip_h = true
		
		# for stopwatch in stopwatches:
		# 	if stopwatch.coords == tile.coords:
		# 		stopwatch.global_position = tile.global_position

	assert(found_start)

func snap_entities(entities_to_snap: Array) -> void:
	for child in entities_to_snap: 
		var new_pos = tiles.map_to_local(tiles.local_to_map(child.position))
		if child.position != new_pos:
			push_warning("Entity at position %s has been autosnapped to %s." % [child.position, new_pos])
			child.position = new_pos

func toggle_layer(layer_to_toggle: Node2D) -> void:
	for child in layer_to_toggle.get_children():
		child.visible = !child.visible
		child.monitorable = !child.monitorable

# Attempts to move the player in their desired direction.
func move_player(direction: Vector2i) -> void:
	player_moved = true
	
	player.coords += direction
	if player.coords not in tiles.get_used_cells():
		print("wow")
		player.coords -= direction
		player_moved = false
		return
	
	var tile_type = tiles.get_cell_tile_data(player.coords).get_custom_data("TileType")

	if tile_type == "Wall":
		player.coords -= direction
		player_moved = false
		return
	elif tile_type == "End":
		player_moved = false
		curr_level += 1
		if curr_level == levels.size():
			curr_level = 0

		change_level()
		return

	player.global_position = tiles.map_to_local(player.coords)

# Resets the player's position to the start of the current level.
func kill_player() -> void:
	player_moved = false
	can_move = false
	moon_bee_timer.stop()
	player.animation_player.play("hurt")
	await player.animation_player.animation_finished
	for tile in tiles.get_used_cells():
		var tile_type = tiles.get_cell_tile_data(tile).get_custom_data("TileType")
		if tile_type == "Start":
			player.global_position = tiles.map_to_local(tile)
			player.coords = tile
			print("Global position: %s, expected position: %s" % [player.global_position, tiles.map_to_local(tile)])
			print("Player coordinates: %s, expected coordinates: %s" % [player.coords, tile])
			print(tile)
	
	for layer_to_untoggle in toggled_layers:
		toggle_layer(layer_to_untoggle)
	
	toggled_layers = []
	
	# for bee in bees:
	# 	bee.coords = bee.initial_coords
	# 	bee.facing = bee.initial_facing
	# 	for tile in tiles:
	# 		if bee.coords == tile.coords:
	# 			bee.global_position = tile.global_position
	# 			break 
	# 	if bee.facing == bee.directions.LEFT:
	# 		bee.sprite.flip_h = true
	# 	else:
	# 		bee.sprite.flip_h = false
	
	# for moon_bee in moon_bees:
	# 	moon_bee.coords = moon_bee.initial_coords
	# 	moon_bee.facing = moon_bee.initial_facing
	# 	for tile in tiles:
	# 		if moon_bee.coords == tile.coords:
	# 			moon_bee.global_position = tile.global_position
	# 			break 
	# 	if moon_bee.facing == moon_bee.directions.LEFT:
	# 		moon_bee.sprite.flip_h = true
	# 	else:
	# 		moon_bee.sprite.flip_h = false
	can_move = true
	moon_bee_timer.start(MOON_BEE_COOLDOWN)

# Changes the scene to the next level.
func change_level() -> void:
	var next_level = levels[curr_level].instantiate()
	remove_child(level)
	level.free()
	add_child(next_level)
	level = next_level
	load_level()

	# 	tile.curr_type = tile.initial_type
	# 	if tile.curr_type == tile.Types.START:
	# 		player.global_position = tile.global_position
	# 		player.coords = tile.coords # this line isn't here in the repo!!!
	
	# for bee in bees:
	# 	bee.coords = bee.initial_coords
	# 	bee.facing = bee.initial_facing
	# 	if bee.facing == bee.directions.LEFT:
	# 		bee.sprite.flip_h = true
	# 	else:
	# 		bee.sprite.flip_h = false
	
	# for moon_bee in moon_bees:
	# 	moon_bee.coords = moon_bee.initial_coords
	# 	moon_bee.facing = moon_bee.initial_facing
	# 	if moon_bee.facing == moon_bee.directions.LEFT:
	# 		moon_bee.sprite.flip_h = true
	# 	else:
	# 		moon_bee.sprite.flip_h = false
	# update_tile_sprites()

# Moves a bee's position based on its direction.
func move_bee(bee : Area2D) -> void:
	var direction : Vector2i
	match bee.facing:
		bee.directions.LEFT:
			direction = Vector2i.LEFT
		bee.directions.RIGHT:
			direction = Vector2i.RIGHT
		bee.directions.UP:
			direction = Vector2i.UP
		bee.directions.DOWN:
			direction = Vector2i.DOWN
	
	if bee.coords.x + direction.x >= level.board_area.x or bee.coords.y + direction.y >= level.board_area.y or bee.coords.x + direction.x < 0 or bee.coords.y + direction.y <0:
		direction *= -1
		change_bee_direction(bee)
	
	bee.coords += direction
	
	for tile in tiles:
		if bee.coords == tile.coords && tile.curr_type != tile.Types.WALL:
			bee.global_position = tile.global_position
			break
		elif bee.coords == tile.coords && tile.curr_type == tile.Types.WALL:
			bee.coords -= direction
			change_bee_direction(bee)
			if !bee.rebounded:
				bee.rebounded = true
				# move_bee(bee)
			elif bee.rebounded:
				change_bee_direction(bee)
	bee.rebounded = false

# Changes the bee's direction to the opposite of what it is currently facing.
func change_bee_direction(bee : Area2D) -> void:
	match bee.facing:
		bee.directions.LEFT:
			bee.sprite.flip_h = false
			bee.facing = bee.directions.RIGHT
		bee.directions.RIGHT:
			bee.sprite.flip_h = true
			bee.facing = bee.directions.LEFT
		bee.directions.UP:
			bee.facing = bee.directions.DOWN
		bee.directions.DOWN:
			bee.facing = bee.directions.UP

# Lowers the timer's value by 1 every second.
func _on_seconds_timer_timeout() -> void:
	time_left -= 1
	timer_label.text = str(time_left)
	if time_left > 0:
		seconds_timer.start(1)
	else:
		seconds_timer.stop()
		print("Game Over!")

# # Determines whether or not the player has collected a stopwatch.
# func check_stopwatch_collision(stopwatch : Area2D) -> void:
# 	if player.coords == stopwatch.coords && !stopwatch.collected:


# Moves all moon bees when the movement cooldown ends.
func _on_moon_bee_timer_timeout() -> void:
	for moon_bee in moon_bees:
		if !moon_bee.rebounded:
			pass
			# move_bee(moon_bee)
	moon_bee_timer.start(MOON_BEE_COOLDOWN)

func _on_player_area_entered() -> void:
	var touching = player.get_overlapping_areas()
	for touched in touching:
		if touched.name.begins_with("MoonBee") or touched.name.begins_with("StarBee") or touched.name.begins_with("Spikes"):
			kill_player()
			return
		elif touched.name.begins_with("Button"):
			var layer = touched.get_parent()
			if layer not in toggled_layers:
				toggle_layer(layer)
				toggled_layers.append(layer)
		elif touched.name.begins_with("Stopwatch"):
				touched.sprite.visible = false
				touched.monitorable = false
				for second in touched.value:
					time_left += 1
					timer_label.text = str(time_left)
					await get_tree().create_timer(0.05).timeout
