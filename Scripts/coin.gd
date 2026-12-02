extends AnimatedSprite2D

@export var float_height: float = 8.0
@export var float_speed: float = 2.0

var start_y: float
var time_passed: float = 0.0


func _ready():
	start_y = position.y

	# Play the coin spinning animation
	play("default")

	# Connect the collection signal
	$Area2D.body_entered.connect(_on_body_entered)


func _process(delta):
	# Float up and down
	time_passed += delta

	position.y = start_y + sin(time_passed * float_speed) * float_height


func _on_body_entered(body: Node2D):
	if body.is_in_group("Player"):
		if body.has_method("add_coin"):
			body.add_coin()

		# Disappear after collecting
		queue_free()
