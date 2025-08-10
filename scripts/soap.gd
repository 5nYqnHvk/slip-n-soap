extends CharacterBody2D

#state
var grounded := false
var stunned := false
var onSlope := false
enum state {IDLE,WALKING,CHARGING,JUMPING,FALLING,SPLAT}
var currentState = state.IDLE

# character
var moveSpeed = 84
var gravity = 800
var maxSpeed : float = 600

var minPower : float = 0.3
var maxPower : float = 2
var jumpPower : float = 0
var maxJump : float = 200
const jumpHMultiplier = 2.3
var jumpPowerStep := 3.0

const bounceMultiplier = 0.5
var bounceVelocityThreshold : float = moveSpeed / 2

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

func check_bounces():
	# Side bounces
		if $BounceArea.overlaps_body(mapCollisions[0]) and not grounded:
			if abs(velocity.x) > bounceVelocityThreshold:
				velocity.x = velocity.bounce(velocity.normalized()).x*bounceMultiplier
			else: velocity.x = velocity.bounce(velocity.normalized()).x
			stunned = true
		# Head bounces
		if $HeadBounceArea.overlaps_body(mapCollisions[0]):
			velocity.y = velocity.bounce(velocity.normalized()).y*bounceMultiplier*0.6
			if abs(velocity.x) > bounceVelocityThreshold: velocity.x *= bounceMultiplier
			
func jump(power,dir):
	if power < minPower: power = minPower
	currentState = state.JUMPING
	velocity.y -= maxJump * power
	if dir == 0:
		velocity.x = 0
	elif dir == -1:
		velocity.x = dir*moveSpeed*jumpHMultiplier
	else:
		velocity.x = dir*moveSpeed*jumpHMultiplier
	jumpPower = 0
	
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

	if grounded and not stunned:
		if jump_pressing:
			currentState = state.CHARGING
			jumpPower += jumpPowerStep * delta
			jumpPower = clamp(jumpPower, minPower, maxPower)
			velocity.x = 0

			if left_pressing and not right_pressing:
				velocity.x = -moveSpeed * 0.3
			elif right_pressing and not left_pressing:
				velocity.x = moveSpeed * 0.3

		elif currentState == state.CHARGING and not jump_pressing:
			var jump_dir = 0
			if left_pressing and not right_pressing:
				jump_dir = -1
			elif right_pressing and not left_pressing:
				jump_dir = 1
			jump(clamp(jumpPower, minPower, maxPower), jump_dir)
			jumpPower = 0

		elif currentState != state.CHARGING:
			if left_pressing and not right_pressing:
				move_left()
			elif right_pressing and not left_pressing:
				move_right()
			else:
				velocity.x = 0
				currentState = state.IDLE
	else:
		if currentState == state.JUMPING or currentState == state.FALLING:
			var air_friction = 8
			if left_pressing and not right_pressing:
				velocity.x = max(velocity.x - air_friction * delta, -moveSpeed * 0.7)
			elif right_pressing and not left_pressing:
				velocity.x = min(velocity.x + air_friction * delta, moveSpeed * 0.7)
			else:
				if velocity.x > 0:
					velocity.x = max(velocity.x - air_friction * delta, 0)
				elif velocity.x < 0:
					velocity.x = min(velocity.x + air_friction * delta, 0)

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
