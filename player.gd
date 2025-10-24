extends Area2D
signal hit

@export var speed = 400
var screen_sise

func _ready():
	hide()
	screen_sise = get_viewport_rect().size
	
func _process(delta: float):
	var velocity = Vector2.ZERO
	var current_speed = speed
	
	velocity = Input.get_vector("move_left","move_right","move_up","move_down")
	
	if Input.is_action_pressed("focus_mode"):
		current_speed = speed/2
	if Input.is_action_just_released("focus_mode"):
		current_speed = speed
	
	if velocity.length() > 0:
		velocity = velocity.normalized() * current_speed
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()
	
	position += velocity * delta
	position = position.clamp(Vector2.ZERO, screen_sise)
	
	if velocity.x != 0:
		$AnimatedSprite2D.animation = 'walk'
		$AnimatedSprite2D.flip_v = false
		$AnimatedSprite2D.flip_h = velocity.x < 0
	elif velocity.y !=0:
		$AnimatedSprite2D.animation = 'up'
		$AnimatedSprite2D.flip_h = false
		$AnimatedSprite2D.flip_v = velocity.y > 0
		


func _on_body_entered(_body: Node2D) -> void:
	hide()
	hit.emit()
	$CollisionShape2D.set_deferred("disabled", true)
	
func start(pos):
	position = pos
	show()
	$CollisionShape2D.disabled = false
