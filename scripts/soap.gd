extends CharacterBody2D

#state
var grounded := false
var stunned := false
var onSlope := false
enum state {IDLE,WALKING,CHARGING,JUMPING,FALLING,SPLAT}
@export var currentState = state.IDLE

# character
@export var moveSpeed = 84
@export var gravity = 800
var maxSpeed : float = 600

# nodes
@onready var sprite = $ColorRect
@onready var collisionShape = $CollisionShape2D
@onready var mapCollisions = get_tree().get_nodes_in_group("map_collision")

# button state
var jump_pressing : bool
var left_pressing : bool
var right_pressing : bool

func _physics_process(delta):
	check_grounded()
	if grounded and not onSlope:
		velocity.y = 0

	inputs(delta)
	apply_gravity(delta)
	handle_movement(delta)
	
func check_grounded():
	if $GroundedArea.overlaps_body(mapCollisions[0]) and (get_floor_normal() != Vector2(0,0)):
		grounded = true
	else:
		grounded = false

func move_right():
	if currentState != state.SPLAT:
		currentState = state.WALKING
		velocity.x = moveSpeed

func move_left():
	if currentState != state.SPLAT:
		currentState = state.WALKING
		velocity.x = -moveSpeed
			
func inputs(delta):
	left_pressing = Input.is_action_pressed("ui_left") 
	right_pressing = Input.is_action_pressed("ui_right") 
	jump_pressing = Input.is_action_pressed("ui_accept")
	
	if (right_pressing and grounded and currentState != state.JUMPING and canMove())  and not (left_pressing or jump_pressing):
		move_right()
	elif (left_pressing and grounded and currentState != state.JUMPING and canMove()) and not (right_pressing or jump_pressing):
		move_left()
	else:
		velocity.x = 0
		if grounded and currentState != state.JUMPING:
			currentState = state.IDLE

func apply_gravity(delta):
	velocity.y += gravity * delta
	if currentState == state.JUMPING and velocity.y > 0:
		currentState = state.FALLING
	if velocity.y > maxSpeed and not grounded:
		velocity.y = maxSpeed

func handle_movement(_delta):
	move_and_slide()

func canJump():
	if grounded and not stunned:
		return true
	else:
		return false

func canMove():
	if grounded and not stunned and not onSlope:
		return true
	else:
		return false
