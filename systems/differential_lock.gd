class_name DifferentialLockSystem
extends Node

@export var vehicle: VehicleBody3D
@export var lock_front: bool = true
@export var lock_rear: bool = true
@export var lock_center: bool = true
@export var low_range_4wd: bool = true

@export var final_drive_ratio: float = 4.1
@export var low_range_multiplier: float = 2.72

func _physics_process(delta: float) -> void:
	if not vehicle:
		return
	
	var engine_torque := vehicle.engine_force
	var multiplier := low_range_multiplier if low_range_4wd else 1.0
	var total_torque := engine_torque * final_drive_ratio * multiplier
	
	# Distribute power based on differential locks
	var wheel_count := 4
	var torque_per_wheel := total_torque / wheel_count
	
	for i in range(vehicle.get_child_count():
		var child := vehicle.get_child(i)
		if child is VehicleWheel3D:
			if lock_center and lock_front and lock_rear:
				child.engine_force = torque_per_wheel
			else:
				# Open differential slip simulation
				var slip := randf_range(0.85, 1.15)
				child.engine_force = torque_per_wheel * slip
