class_name BeamNGSoftBodyChassis
extends Node3D

@export var vehicle_body: VehicleBody3D
@export var node_density: float = 1.2
@export var deformation_limit: float = 0.45
@export var spring_stiffness: float = 24000.0
@export var damping: float = 1800.0

var chassis_nodes: Array[Dictionary] = []
var beam_connections: Array[Dictionary] = []

func _ready() -> void:
	if not vehicle_body:
		vehicle_body = get_parent() as VehicleBody3D
	_initialize_mesh_nodes()

func _initialize_mesh_nodes() -> void:
	var mesh_instance := vehicle_body.get_node_or_null("VisualMesh") as MeshInstance3D
	if not mesh_instance or not mesh_instance.mesh:
		return
	
	var sm := mesh_instance.mesh as SurfaceTool
	var im := ImmediateMesh.new()
	
	# Generate soft-body structural nodes along bounding box
	var aabb := mesh_instance.get_aabb()
	for x_i in range(3):
		for y_i in range(3):
			for z_i in range(4):
				var pos := Vector3(
					aabb.position.x + aabb.size.x * (x_i / 2.0),
					aabb.position.y + aabb.size.y * (y_i / 2.0),
					aabb.position.z + aabb.size.z * (z_i / 3.0)
				)
				chassis_nodes.append({
					"id": chassis_nodes.size(),
					"initial_pos": pos,
					"current_pos": pos,
					"velocity": Vector3.ZERO,
					"mass": node_density
				})
	
	# Connect neighboring nodes with virtual springs (Beams)
	for i in range(chassis_nodes.size()):
		for j in range(i + 1, chassis_nodes.size()):
			var dist = chassis_nodes[i].initial_pos.distance_to(chassis_nodes[j].initial_pos)
			if dist < 1.8:
				beam_connections.append({
					"node_a": i,
					"node_b": j,
					rest_length": dist,
					"broken": false
				})

func _physics_process(delta: float) -> void:
	if chassis_nodes.is_empty():
		return
	
	# Solve structural spring constraints (Verlet / Hooke integration)
	for beam in beam_connections:
		if beam.broken:
			continue
		var n_a: Dictionary = chassis_nodes[beam.node_a]
		var n_b: Dictionary = chassis_nodes[beam.node_b]
		
		var delta_vec: Vector3 = n_b.current_pos - n_a.current_pos
		var current_len := delta_vec.length()
		if current_len < 0.0001:
			continue
		
		var diff := (current_len - beam.rest_length) / current_len
		var deformation_ratio := abs(current_len - beam.rest_length) / beam.rest_length
		
		if deformation_ratio > deformation_limit:
			beam.broken = true
			continue
		
		var correction := delta_vec * diff * 0.5 * spring_stiffness * delta
		n_a.current_pos += correction
		n_b.current_pos -= correction
