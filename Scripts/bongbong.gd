extends CharacterBody2D

class_name bongbong

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

enum PlayerMode {
	NORMAL,
	PRES,
}

# References
@onready var animated_sprite_2d = $AnimatedSprite2D as BongbongAnimatedSprite
@onready var area_2d = $Area2D
@onready var area_collision_shape = $Area2D/AreaCollisionShape2D
@onready var body_collision_shape = $BodyCollisionShape2D

@export_group("Locomotion")
@export var run_speed_damping = 0.5
@export var speed = 200.0
@export var jump_velocity = -350.0
@export_group("")

@export_group("Stomping enemies")
@export var min_stomp_degree = 35.0
@export var max_stomp_degree = 145.0
@export var stomp_y_velocity = -150.0
@export_group("")

@export_group("Camera sync")
@export var camera_sync: Camera2D
@export var should_camera_sync: bool = true
@export_group("")

var player_mode = PlayerMode.NORMAL
var is_dead = false


func _physics_process(delta):
	if is_dead:
		return

	if not is_on_floor():
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= 0.5

	var direction = Input.get_axis("left", "right")

	if direction:
		velocity.x = lerpf(
			velocity.x,
			speed * direction,
			run_speed_damping * delta
		)
	else:
		velocity.x = move_toward(
			velocity.x,
			0,
			speed * delta
		)

	animated_sprite_2d.trigger_animation(
		velocity,
		direction,
		player_mode
	)

	move_and_slide()


func _process(_delta):
	if should_camera_sync and camera_sync != null:
		if global_position.x > camera_sync.global_position.x:
			camera_sync.global_position.x = global_position.x


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area is Enemy:
		handle_enemy_collision(area)


func handle_enemy_collision(enemy: Enemy):
	if enemy == null or is_dead:
		return

	var angle_of_collision = rad_to_deg(
		position.angle_to_point(enemy.position)
	)

	if angle_of_collision > min_stomp_degree and angle_of_collision < max_stomp_degree:
		enemy.die()
		on_enemy_stomped()
	else:
		die()


func on_enemy_stomped():
	velocity.y = stomp_y_velocity


func die():
	if player_mode == PlayerMode.NORMAL and not is_dead:
		is_dead = true

		animated_sprite_2d.play("death")

		set_collision_layer_value(1, false)
		set_collision_mask_value(1, false)

		set_physics_process(false)

		var death_tween = create_tween()

		death_tween.tween_property(
			self,
			"position",
			position + Vector2(0, -48),
			0.5
		)

		death_tween.chain().tween_property(
			self,
			"position",
			position + Vector2(0, 256),
			1.0
		)

		death_tween.tween_callback(
			func():
				get_tree().reload_current_scene()
		)
	else:
		print("Pres to normal")
