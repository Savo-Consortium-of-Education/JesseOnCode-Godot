extends Camera3D

@export var rotation_speed := 0.01
@export var min_pitch := -80.0
@export var max_pitch := 80.0
@export var zoom_speed := 1.0
@export var min_zoom := 3.0
@export var max_zoom := 20.0

@export var shake_strength := 0.5
@export var shake_fade := 5.0

var pitch := 0.0
var shake_amount := 0.0
@onready var start_position := position
@onready var projectile_label: Label = %ProjectileLabel


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("fire"):
		print("Fire!")
		fire()
	
	# Handle camera shake decay and application
	shake_amount = lerp(shake_amount, 0.0, shake_fade * delta)
	position = start_position + Vector3(
		randf_range(-shake_amount, shake_amount),
		randf_range(-shake_amount, shake_amount),
		0
	)

var projectile = preload("res://scenes/projectile.tscn")
const max_projectiles = 3;
var current_projectiles = max_projectiles;

func fire():
	# early out if there are no projectiles left
	if current_projectiles <= 0:
		return
	# substrack one from the amount of projectiles
	current_projectiles -= 1
	projectile_label.text = "Projectiles: " + str(current_projectiles)
	
	# Instantiate projectile
	var p = projectile.instantiate()
	
	# Add to current scene
	get_tree().current_scene.add_child(p)
	
	# Spawn from "gun" position (camera offset)
	p.global_position = global_position + Vector3(0, 1, 0)
	
	# Calculate the direction and apply impulse force
	var direction = -global_transform.basis.z.normalized()
	const force = 1500
	
	p.apply_central_impulse(direction * force)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_action_pressed("camera_rotate"):
		var camera_pivot = get_parent()
		
		# Horizontal rotation around tower
		var rotation_x = -event.relative.x * rotation_speed
		camera_pivot.rotate_y(rotation_x)
		
		# Vertical camera tilt
		pitch -= event.relative.y * rotation_speed
		pitch = clamp(pitch,
			deg_to_rad(min_pitch),
			deg_to_rad(max_pitch)
		)
		camera_pivot.rotation.x = pitch
		
	elif event.is_action_pressed("camera_zoom_in"):
		zoom(-zoom_speed)
	elif event.is_action_pressed("camera_zoom_out"):
		zoom(zoom_speed)

func zoom(amount: float):
	# Use self.position or position instead of undefined 'camera'
	position.z = clamp(
		position.z + amount,
		min_zoom,
		max_zoom
	)

func trigger_shake(amount: float):
	shake_amount = shake_strength * amount
