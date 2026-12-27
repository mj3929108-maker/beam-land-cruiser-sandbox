class_name CharacterVehicleTransition
extends Node

@export var character_path: NodePath
@export var vehicle_path: NodePath
@export var camera_arm_path: NodePath
@export var enter_exit_action: String = "interact"

@onready var character: Node3D = get_node(character_path) as Node3D
@onready var vehicle: VehicleBody3D = get_node(vehicle_path) as VehicleBody3D
@onready var camera_arm: SpringArm3D = get_node(camera_arm_path) as SpringArm3D

var is_in_vehicle: bool = false
signal transition_completed(in_vehicle: bool)

func _ready() -> void:
	if character and vehicle:
		call_deferred("_set_initial_state")

func _set_initial_state() -> void:
	_switch_to_character()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(enter_exit_action):
		toggle_vehicle_state()

func toggle_vehicle_state() -> void:
	if is_in_vehicle:
		_exit_vehicle()
	else:
		_try_enter_vehicle()

func _try_enter_vehicle() -> void:
	if character.global_position.distance_to(vehicle.global_position) < 3.5:
		_switch_to_vehicle()

func _switch_to_vehicle() -> void:
	is_in_vehicle = true
	character.visible = false
	character.set_process(false)
	character.set_physics_process(false)
	
	var char_col = character.get_node_or_null("CollisionShape3D")
	if char_col and char_col is CollisionShape3D:
		char_col.disabled = true
	
	var vehicle_cam = vehicle.get_node_or_null("VehicleCameraArm")
	if vehicle_cam and vehicle_cam is SpringArm3D:
		vehicle_cam.current = true
	
	vehicle.set_process(true)
	vehicle.set_physics_process(true)
	emit_signal("transition_completed", true)

func _exit_vehicle() -> void:
	var exit_pos = vehicle.global_position + (vehicle.transform.basis.x * 2.2)
	exit_pos.y += 0.5
	character.global_position = exit_pos
	_switch_to_character()
	var char_cam = character.get_node_or_null("CharacterCameraArm")
	if char_cam and char_cam is SpringArm3D:
		char_cam.current = true
	emit_signal("transition_completed", false)

func _switch_to_character() -> void:
	is_in_vehicle = false
	character.visible = true
	character.set_process(true)
	character.set_physics_process(true)
	
	var char_col = character.get_node_or_null("CollisionShape3D")
	if char_col and char_col is CollisionShape3D:
		char_col.disabled = false
	
	vehicle.set_process(false)
	vehicle.set_physics_process(false)
