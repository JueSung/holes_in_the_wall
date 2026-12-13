extends CharacterBody2D
class_name Player

@export var player_num : int = 1

var gravity := 1875.
# const FRICTION_FACTOR_WALL = .05 # slow descent while on wall
const HORIZONTAL_SPEED: = 400.
const HORIZONTAL_AIR_FRICTION := 4000. # factor in which slows down horizontal velocity while in air
const JUMP_SPEED := 750.

const MAX_VERTICAL_SPEED = 1500


const DASH_SPEED := 800.
const DASH_TIME := .18 # seconds (time length of dash)
var dash_timer := 0.0

const DASH_PAUSE_TIME := .017 * 3 # time freezes between dash button pressed and dash happening
var dash_pause_timer := 0.0
var dash_velocity_to_be := Vector2(0.0, 0.0) # gets set when dash activated, gets actually used when pause_timer done

var has_jumped: bool = false # so cant double jump
var has_released_up: bool = true # since last thing that occurred with up so that new action can be processed (basically to be able to effectively jump out of dash)
var dashing: bool = false
var has_dashed: bool = false # can only dash once per "air cycle" can't dash jump infinitely max should be jump dash jump
var has_released_dash: bool = true
var dash_cooldown_timer := 0.0
const DASH_COOLDOWN := 0.4 # half second cooldown cant just spam dash

var wall_clutching: bool = false
const WALL_CLUTCH_FALL_SPEED: float = 70.
const WALL_JUMP_HOR_SPEED: float = 350. # horizontal jump speed off of wall_jump
const HORIZONTAL_WALL_JUMP_AIR_FRICTION := 850.
const WALL_JUMP_FRICTION_TIME: float = .5 # time higher friction is applied
var wall_jump_friction_timer:= 0.0


var last_tick_on_floor: bool = true # on_floor from last tick - used for coyote time and landing animation
var COYOTE_TIME := .05 # you get this many seconds to after falling off edge or dash ending to jump still
var COYOTE_TIME_POST_DASH := 0.1 # for after dashing, need a bit more maybe keep TODO
var coyote_timer := 0.

var prev_nonzero_dir := Vector2i(0,0) # for animation stuff (specifically nonzero for horizontal)
var prev_dir := Vector2i(0,0) # actual prev_dir
var prev_velocity := Vector2(0,0)
var land_finished := true # for moving from animation "land" to "idle" or "run"
const LAND_SPEED_THRESHOLD := 800. # vertical speed cutoff to run "land" animation

var animatedSprite = null



# device number
# -1, -2, ... coorespond to keyboards
# 0, 1, 2, ... coorespond to controllers
var device_num := -1 
var input_extension: String = "_keyboard1" # default
# list of input extensions (for identifying inputs from inputmap)
# _keyboard1 (wasd, v)
# _keyboard2 (arrows, \)
# _keyboard3 (ijkl, [)
# Controller

var inputs := {
	"up" : false,
	"up_dir": false, # used for dash only not jump
	"down" : false,
	"left" : false,
	"right" : false,
	"dash" : false,
	

}

var color := "" # will be set prior to instantiation if desire alternate color other than default white

func set_player_num(num: int):
	player_num = num

func set_device_num(num:int):
	device_num = num
	if num < 0: # keyboard
		set_input_set("_keyboard" + str(-1 * num))
	else: # controller
		set_input_set("Controller")

func get_device_num():
	return device_num

func set_input_set(extension:String):
	input_extension = extension

func _ready() -> void:
	$crouch_hitbox.disabled = true
	$Hurtbox/crouch_hitbox.disabled = true
	set_physics_process(false)
	set_process(false)

	$AnimatedSprite2D_white.visible = false
	$AnimatedSprite2D_blue.visible = false
	$AnimatedSprite2D_green.visible = false
	$AnimatedSprite2D_red.visible = false
	$AnimatedSprite2D_purple.visible = false
	$AnimatedSprite2D_pink.visible = false
	$AnimatedSprite2D_yellow.visible = false
	$AnimatedSprite2D_orange.visible = false
	$AnimatedSprite2D_cyan.visible = false
	if color == "":
		set_color("white")
	else:
		set_color(color)
	set_animation("idle", Vector2i(0,0))

func set_color(color_: String):
	color = color_
	if animatedSprite:
		animatedSprite.visible = false
	
	animatedSprite = get_node("AnimatedSprite2D_" + color_)
	animatedSprite.visible = true
	# match color:
	# 	"white":
	# 		animatedSprite = $AnimatedSprite2D
	# 		animatedSprite.visible = true
	# 	"blue":
	# 		animatedSprite = $AnimatedSprite2D_blue
	# 		animatedSprite.visible = true
	# 	"green":
	# 		animatedSprite = $AnimatedSprite2D_green
	# 		animatedSprite.visible = true
	# 	"red":
	# 		animatedSprite = $AnimatedSprite2D_red
	# 		animatedSprite.visible = true
	# 	_:
	# 		print("idk this player color")
			
func get_color() -> String:
	return color

# used for taking in inputs
func _process(_delta):
	if input_extension == "Controller":
		inputs["up"] = Input.is_joy_button_pressed(device_num, JOY_BUTTON_A) || Input.is_joy_button_pressed(device_num, JOY_BUTTON_Y)
		inputs["up_dir"] = Input.get_joy_axis(device_num, JOY_AXIS_LEFT_Y) < -.45
		inputs["down"] = Input.get_joy_axis(device_num, JOY_AXIS_LEFT_Y) > .45
		inputs["left"] = Input.get_joy_axis(device_num, JOY_AXIS_LEFT_X) < -.45
		inputs["right"] = Input.get_joy_axis(device_num, JOY_AXIS_LEFT_X) > .45
		inputs["dash"] = Input.is_joy_button_pressed(device_num, JOY_BUTTON_X) || Input.get_joy_axis(device_num, JOY_AXIS_TRIGGER_RIGHT) > .45
	else:

		for input in inputs:
			if Input.is_action_pressed(input+input_extension): # maps it to correct map thing or whatever in input map
				inputs[input] = true
			else:
				inputs[input] = false
	

func _physics_process(delta: float) -> void:
	if dash_pause_timer > 0.0:
		dash_pause_timer -= delta
		if dash_pause_timer <= 0.0:
			velocity = dash_velocity_to_be
			dashing = true
			dash_timer = DASH_TIME
	if dashing:
		dash_timer -= delta
		if dash_timer <= 0:
			dashing = false
			velocity *= Vector2(0.5, 0.7)
			coyote_timer = COYOTE_TIME_POST_DASH
			dash_cooldown_timer = DASH_COOLDOWN

			set_animation("idle" if is_on_floor() else "jump", prev_nonzero_dir)

	if coyote_timer > 0:
		coyote_timer -= delta
	if wall_jump_friction_timer > 0:
		wall_jump_friction_timer -= delta
	if dash_cooldown_timer > 0:
		dash_cooldown_timer -= delta

	

	## handle horizontal velocity (just instantaneous probably)
	var dir = Vector2i.ZERO
	if inputs["left"]:
		dir.x -= 1
	if inputs["right"]:
		dir.x += 1
	
	if !dashing && dash_pause_timer <= 0 && is_on_floor(): # don't do while dashing or while in air (for in air, will be gradual slow)
		velocity.x = dir.x * HORIZONTAL_SPEED

		if abs(velocity.x) > 0:
			set_animation("run", dir)
		else:
			if animatedSprite.animation != "idle":
				set_animation("idle", dir)

	# WALL CLUTCHING------------------------------------------------------------------------------------------------------------------------------
	# var friction_factor := 1. # default 1 aka no friction
	if is_on_wall() && !is_on_floor():
			
		if wall_jump_friction_timer > 0.0:
			wall_jump_friction_timer = 0.0
		
		if dir.length() != 0 && abs(get_wall_normal().angle_to(dir)) > .75 * PI:
			wall_clutching = true
			coyote_timer = COYOTE_TIME # for jumping off wall
			#TODO animation clutching wall type prep for jumping anyway
			if dashing:
				dashing = false
				dash_cooldown_timer = DASH_COOLDOWN
			has_dashed = false # TODO maybe turn off basically refreshes dash when clutching wall
			
			set_animation("wall_clutch", dir)
		else:
			wall_clutching = false
			if animatedSprite.animation == "wall_clutch":
				set_animation("idle" if is_on_floor() else "jump", dir)
	else:
		wall_clutching = false
		if animatedSprite.animation == "wall_clutch":
			set_animation("idle" if is_on_floor() else "jump", dir)
		
	
	
	# Applying vertical gravity -----------------------------------------------------------------------------------------------------------------
	if !is_on_floor():
		if !dashing && dash_pause_timer <= 0: # don't apply gravity if dashing
			if velocity.y < 0: # going up
				if !inputs["up"] && !has_released_up: # runs moment released up while jumping - has_released_up gets set later
					velocity.y /= 2.
					#velocity.y += 2.5 * gravity * delta
				else: # still holding up -- higher jump or released_up already happened, and just still gravity
					if abs(velocity.y) >= 200:
						velocity.y += gravity * delta
					else:
						velocity.y += .75 * gravity * delta
			else: # going down
				if wall_clutching:
					velocity.y = WALL_CLUTCH_FALL_SPEED
				else:
					# TODO remove after getting sprites for jumping/in air
					if abs(velocity.y) >= 200:
						velocity.y += 1.5 * gravity * delta
					else:
						velocity.y += 1. * gravity * delta
		
		
			# diff horizontal velocity stuff while in air
			var alpha = HORIZONTAL_AIR_FRICTION if wall_jump_friction_timer <= 0 else HORIZONTAL_WALL_JUMP_AIR_FRICTION
			velocity.x = move_toward(velocity.x, dir.x * HORIZONTAL_SPEED, alpha * delta)
		
		if last_tick_on_floor && !has_jumped && dash_pause_timer <= 0: # just left floor and wasn't by jumping
			set_animation("jump", dir)
			coyote_timer = COYOTE_TIME
		
	else:
		if dir.x == 0 && inputs["down"]: # not moving and want to crouch
			# set hitbox diff and sprite diff TODO
			set_animation("crouch", dir)
		
		if !last_tick_on_floor && abs(prev_velocity.y) > LAND_SPEED_THRESHOLD: # just landed
			set_animation("land", dir)

		if has_jumped:
			has_jumped = false
		if has_dashed && !inputs["dash"]:
			has_dashed = false
		if wall_jump_friction_timer > 0.0:
			wall_jump_friction_timer = 0.0
	
	# JUMP BLOCK-----------------------------------------------------------------------------------------------------------------------------
	# can jump out of (and cancel) a dash
	if inputs["up"] && (((!has_jumped && (is_on_floor())) || ((dashing || wall_clutching || coyote_timer > 0) && has_released_up))):
		# why_jump(has_jumped, is_on_floor(), dashing, wall_clutching, has_released_up, coyote_timer)
		# print("RAN")
		coyote_timer = 0.
		has_jumped = true
		has_released_up = false
		velocity.y = -1. * JUMP_SPEED
		set_animation("jump", dir) # TODO change to some jump one?

		if dashing:
			dashing = false
			dash_cooldown_timer = DASH_COOLDOWN
			# if was dashing, kill horizontal velocity
			velocity.x = 0

		
		if wall_clutching:
			# override horizontal velocity
			velocity.x = -1 * dir.x * WALL_JUMP_HOR_SPEED
			wall_jump_friction_timer = WALL_JUMP_FRICTION_TIME
	
	if !inputs["up"]:
		has_released_up = true
	if !inputs["dash"]:
		has_released_dash = true


	# DASH BLOCK--------------------------------------------------------------------------------------------------------------------------------------
	if inputs["dash"] && !dashing && !has_dashed && !wall_clutching && has_released_dash && dash_cooldown_timer <= 0.0:
		
		# basicaly overwrite all velocity for dashing in one of the 8 directions
		# get vertical direction
		if inputs["up_dir"]:
			dir.y -= 1
		if inputs["down"]:
			dir.y += 1
		
		if not dir.length() < 0.1: # make sure dir is not basically zero (is like int so should be at least 1 basically)
			has_released_dash = false
			has_released_up = false # so doesn't auto jump if pressed jump again inbetween first jump and dash

			has_dashed = true
			dash_pause_timer = DASH_PAUSE_TIME
			velocity = Vector2(0,0)
			dash_velocity_to_be = DASH_SPEED * Vector2(dir).normalized() # overwites current velocity with dashing stuff
			set_animation("dash", dir)

	
	last_tick_on_floor = is_on_floor()

	# set terminal velocity for falling y # TODO maybe keep idk
	if velocity.y > MAX_VERTICAL_SPEED:
		velocity.y = MAX_VERTICAL_SPEED

	# # TODO idk if like maybe get rid of
	if animatedSprite.animation == "jump":
		animatedSprite.frame = int(abs(velocity.y)**2. / (MAX_VERTICAL_SPEED**2.) * 4)
		# animatedSprite.scale = Vector2(0.6 * (1-abs(velocity.y/6000.)), 0.6 * (1+abs(velocity.y / 6000.)))
	# 	"idle":
	# 		animatedSprite.scale = Vector2(0.6 * (1 - abs(velocity.y/6000.)), 0.6 * (1+abs(velocity.y / 6000.)))
	# 	"run":
	# 		animatedSprite.scale = Vector2(0.6 * (1 - abs(velocity.y/6000.)), 0.6 * (1+abs(velocity.y / 6000.)))
	# 	"dash":
	# 		animatedSprite.scale = Vector2(0.6 * (1 - abs(velocity.y/6000.)), 0.6 * (1+abs(velocity.y / 6000.)))
	# 	"wall_clutch":
	# 		animatedSprite.scale = Vector2(0.1 * (1 - abs(velocity.y/6000.)), 0.1 * (1+abs(velocity.y / 6000.)))

	if !dashing && !dash_pause_timer > 0 && dir.x != prev_nonzero_dir.x:
		set_animation("", dir)
	if dir.x != 0:
		prev_nonzero_dir = dir
	prev_velocity = velocity
	prev_dir = dir

	
	# var before = global_position
	# var velocity_before = velocity

	move_and_slide()

	# var displacement = global_position - before

	# if displacement.length() > 30:
	# 	print("Unexpected movement!")
	# 	print("Before: ", before)
	# 	print("After: ", global_position)
	# 	print("Displacement: ", displacement)
	# 	print("Velocity before: ", velocity_before)
	# 	print("Real velocity: ", get_real_velocity())

	# 	for i in range(get_slide_collision_count()):
	# 		var collision = get_slide_collision(i)
	# 		print("Collided with: ", collision.get_collider())
	# 		print("Normal: ", collision.get_normal())



# dir is vector describing direction looking rn
func set_animation(animation_name, dir):
	
	if animatedSprite.animation == animation_name:
		return
	animatedSprite.rotation = 0
	$CollisionShape2D.rotation = 0
	$Hurtbox/CollisionShape2D.rotation = 0
	if animation_name == "": # prob for setting dir or something
		animation_name = animatedSprite.animation
	match animation_name:
		"idle":
			if animatedSprite.animation == "land" && !land_finished:
				return # allow landing animation prior to idle animation
			animatedSprite.animation = "idle"
			if animatedSprite.flip_h == false:
				animatedSprite.offset = Vector2(5., 37.)
			else:
				animatedSprite.offset = Vector2(-5., 37.)
			animatedSprite.scale = Vector2(0.6, 0.6)
			$CollisionShape2D.disabled = false
			$crouch_hitbox.disabled = true
			$Hurtbox/CollisionShape2D.disabled = false
			$Hurtbox/crouch_hitbox.disabled = true
			animatedSprite.stop()
		"crouch":
			animatedSprite.animation = "crouch"
			if animatedSprite.flip_h == false:
				animatedSprite.offset = Vector2(5., 37.)
			else:
				animatedSprite.offset = Vector2(-5., 37.)
			animatedSprite.scale = Vector2(0.6, 0.6)
			$CollisionShape2D.disabled = true
			$crouch_hitbox.disabled = false
			$Hurtbox/CollisionShape2D.disabled = true
			$Hurtbox/crouch_hitbox.disabled = false
			animatedSprite.stop()
		"run":
			if animatedSprite.animation == "land" && !land_finished:
				return # allow landing animation prior to run animation
			animatedSprite.animation = "run"
			if dir.x > 0:
				animatedSprite.flip_h = false
				animatedSprite.offset = Vector2(4., 37.)
				animatedSprite.scale = Vector2(0.6, 0.6)
			else:
				animatedSprite.flip_h = true
				animatedSprite.offset = Vector2(-4., 37.)
				animatedSprite.scale = Vector2(0.6, 0.6)

			$CollisionShape2D.disabled = false
			$crouch_hitbox.disabled = true
			$Hurtbox/CollisionShape2D.disabled = false
			$Hurtbox/crouch_hitbox.disabled = true

			animatedSprite.play()
		"dash":
			animatedSprite.animation = "dash"
			animatedSprite.flip_h = false
			animatedSprite.offset = Vector2(5., 31.)
			animatedSprite.scale = Vector2(0.6, 0.6)
			animatedSprite.rotation = atan2(dir.y, dir.x) + PI/2.
			$CollisionShape2D.disabled = true
			$CollisionShape2D.rotation = animatedSprite.rotation
			$Hurtbox/CollisionShape2D.rotation = animatedSprite.rotation
			$CollisionShape2D.disabled = false
			$crouch_hitbox.disabled = true
			$Hurtbox/CollisionShape2D.disabled = false
			$Hurtbox/crouch_hitbox.disabled = true

			animatedSprite.play()
		"wall_clutch":
			animatedSprite.animation = "wall_clutch"
			if dir.x > 0:
				animatedSprite.flip_h = false
				animatedSprite.offset = Vector2(-8., 8)
				animatedSprite.scale = Vector2(0.6, 0.6)
			else:
				animatedSprite.flip_h = true
				animatedSprite.offset = Vector2(8., 8)
				animatedSprite.scale = Vector2(0.6, 0.6)

			$CollisionShape2D.disabled = false
			$crouch_hitbox.disabled = true
			$Hurtbox/CollisionShape2D.disabled = false
			$Hurtbox/crouch_hitbox.disabled = true
			animatedSprite.stop()
		"jump":
			if animatedSprite.animation != "jump":
				animatedSprite.animation = "jump"
			var using_dir = dir
			if using_dir.x == 0:
				using_dir.x = 1 if animatedSprite.flip_h == false else -1
			if using_dir.x > 0:
				animatedSprite.flip_h = false
				animatedSprite.offset = Vector2(3., 30.)
				animatedSprite.scale = Vector2(0.6, 0.6)
			else:
				animatedSprite.flip_h = true
				animatedSprite.offset = Vector2(-3., 30.)
				animatedSprite.scale = Vector2(0.6, 0.6)
			if animatedSprite.is_playing():
				animatedSprite.stop()
			$CollisionShape2D.disabled = false
			$crouch_hitbox.disabled = true
			$Hurtbox/CollisionShape2D.disabled = false
			$Hurtbox/crouch_hitbox.disabled = true
		"land":
			animatedSprite.animation = "land"
			var using_dir = dir
			if using_dir.x == 0:
				using_dir.x = 1 if animatedSprite.flip_h == false else -1
			if using_dir.x > 0:
				animatedSprite.flip_h = false
				animatedSprite.offset = Vector2(4., 37.)
			else:
				animatedSprite.flip_h = true
				animatedSprite.offset = Vector2(4., 37.)
			animatedSprite.scale = Vector2(0.6, 0.6)
			$CollisionShape2D.disabled = false
			$crouch_hitbox.disabled = true
			$Hurtbox/CollisionShape2D.disabled = false
			$Hurtbox/crouch_hitbox.disabled = true
			land_finished = false

			animatedSprite.play()
	


func animation_finished() -> void:
	if animatedSprite.animation != "land":
		return
	land_finished = true
	if prev_dir.x != 0:
		set_animation("idle", prev_nonzero_dir)
	else:
		set_animation("run", prev_nonzero_dir)




# just resets buncha stuff
func reset():
	velocity = Vector2.ZERO
	call_deferred("set_animation", "idle", Vector2.ZERO) #set_animation("idle", Vector2.ZERO)
	dash_timer = 0.0
	dash_pause_timer = 0.0
	dash_velocity_to_be = Vector2.ZERO
	has_jumped = false
	has_released_up = true
	dashing = false
	has_dashed = false
	has_released_dash = true
	dash_cooldown_timer = 0.0
	wall_clutching = false
	wall_jump_friction_timer = 0.0
	coyote_timer = 0.0
	prev_nonzero_dir = Vector2i(0,0)
	prev_dir = Vector2i(0,0)
	prev_velocity = Vector2(0,0)
	land_finished = true

	for input in inputs:
		inputs[input] = false
	#:/ think thats everything


func freeze():
	set_physics_process(false)
	set_process(false)
	$CollisionShape2D.disabled = true
	$crouch_hitbox.disabled = true
	$Hurtbox/CollisionShape2D.disabled = true
	$Hurtbox/crouch_hitbox.disabled = true
	modulate = Color(1,1,1,.3)

func enable_hitboxes():
	$CollisionShape2D.disabled = false
	$crouch_hitbox.disabled = false
	$Hurtbox/CollisionShape2D.disabled = false
	$Hurtbox/crouch_hitbox.disabled = false

# only really lasts if physics_process false cuz then just sets animation which does hitbox stuff
func disable_hitboxes():
	$CollisionShape2D.disabled = true
	$crouch_hitbox.disabled = true
	$Hurtbox/CollisionShape2D.disabled = true
	$Hurtbox/crouch_hitbox.disabled = true


# for testing
# (((!has_jumped && (is_on_floor())) || ((dashing || wall_clutching || coyote_timer > 0) && has_released_up)))
func why_jump(has_jumped_, is_on_floor_, dashing_, wall_clutching_, has_released_up_, coyote_timer_):
	print("!has_jumped && is_on_floor(): ", !has_jumped_ && is_on_floor_)
	print("dashing && has_released_up: ", dashing_ && has_released_up_)
	print("wall_clutching && has_released_up: ", wall_clutching_ && has_released_up_)
	print("coyote_timer > 0 && has_released_up: ", coyote_timer_ > 0 && has_released_up)
