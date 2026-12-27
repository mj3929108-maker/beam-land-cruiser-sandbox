class_name OpenWorldAAADirector
extends Node3D

@export var player_target: Node3D
@export var chunk_size: float = 250.0
@export var view_distance_chunks: int = 4

var active_chunks: Dictionary = {}
var city_map_scene: PackedScene = preload("res://assets/models/map_city_large.glb")
var palm_tree_scene: PackedScene = preload("res://assets/models/world_tree.glb")
var house_scene: PackedScene = preload("res://assets/models/world_building.glb")

func _ready() -> void:
	if not player_target:
		var p := get_tree().get_first_node_in_group("player")
		if p:
			player_target = p

func _process(_delta: float) -> void:
	if not player_target:
		return
	
	var p_pos := player_target.global_position
	var current_chunk_x := int(floor(p_pos.x / chunk_size))
	var current_chunk_z := int(floor(p_pos.z / chunk_size))
	
	var needed_chunks: Array[Vector2i] = []
	for x in range(-view_distance_chunks, view_distance_chunks + 1):
		for z in range(-view_distance_chunks, view_distance_chunks + 1):
			var chunk_coord := Vector2i(current_chunk_x + x, current_chunk_z + z)
			needed_chunks.append(chunk_coord)
			if not active_chunks.has(chunk_coord):
				_spawn_chunk(chunk_coord)
	
	# Unload far chunks
	var keys_to_remove: Array[Vector2i] = []
	for coord in active_chunks.keys():
		if not coord in needed_chunks:
			keys_to_remove.append(coord)
			
	for coord in keys_to_remove:
		var node: Node3D = active_chunks[coord]
		node.queue_free()
		active_chunks.erase(coord)

func _spawn_chunk(coord: Vector2i) -> void:
	var chunk_root := Node3D.new()
	chunk_root.name = "Chunk_%d_%d" % [coord.x, coord.y]
	chunk_root.global_position = Vector3(coord.x * chunk_size, 0, coord.y * chunk_size)
	
	# Instantiate City Map Base
	var city_inst := city_map_scene.instantiate() as Node3D
	city_inst.position = Vector3.ZERO
	chunk_root.add_child(city_inst)
	
	# Scatter realistic props (Trees & Buildings)
	for i in range(3):
		var tree := palm_tree_scene.instantiate() as Node3D
		tree.position = Vector3(randf_range(-100, 100), 0, randf_range(-100, 100))
		chunk_root.add_child(tree)
		
		var house := house_scene.instantiate() as Node3D
	house.position = Vector3(randf_range(-100, 100), 0, randf_range(-100, 100))
		chunk_root.add_child(house)
	
	add_child(chunk_root)
	active_chunks[coord] = chunk_root
