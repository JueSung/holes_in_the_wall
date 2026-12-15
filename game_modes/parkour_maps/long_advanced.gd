extends Node2D
class_name ParkourLongAdvanced

func _ready() -> void:
	# get_parent().current_checkpoint = $Checkpoint5
	get_parent().reset_to_checkpoint.connect(reset_to_checkpoint)
	get_parent().checkpoint_reached.connect(checkpoint_reached)

	set_physics_process(false)


func reset_to_checkpoint(_checkpoint):
	# area 1
	set_object_position($move1, Vector2(925,248))
	set_object_position($move1_1, Vector2(920,240))
	set_object_position($move2,Vector2(1841,-3920))
	set_object_position($move3_1,Vector2(4500,2720))
	set_object_position($move3_2,Vector2(4403,2720))
	set_object_position($move3_3,Vector2(4592,2720))
	set_object_position($move3_41,Vector2(5029, 1621))
	set_object_position($move3_42,Vector2(5280, 2375))
	set_object_position($move3_43,Vector2(5280, 3385))
	set_object_position($move3_44,Vector2(7553, 3024))
	set_object_position($move3_45,Vector2(6379, 873))
	set_object_position($move3_46,Vector2(2856, 2796))
	set_object_position($move4_1,Vector2(6951, 390))
	set_object_position($move4_2,Vector2(8132, 390))
	set_object_position($move4_8,Vector2(9268, 390))
	set_object_position($move4_3,Vector2(6969, 1418))
	set_object_position($move4_4,Vector2(6969, 2082))
	set_object_position($move4_5,Vector2(6969, 2085))
	set_object_position($move4_6,Vector2(8858, -1765))
	set_object_position($move4_7,Vector2(10379, -239))
	set_object_position($move9,Vector2(5403, -4437))


	# checkpoint_reached($Checkpoint5)
	

func set_object_position(body, pos:Vector2):
	var t = body.transform
	t.origin = pos
	PhysicsServer2D.body_set_state(body.get_rid(),PhysicsServer2D.BODY_STATE_TRANSFORM, t)


# for resetting/stopping previous movements and starting new ones
func checkpoint_reached(checkpoint):
	if checkpoint == null:
		$move1.linear_velocity=Vector2.ZERO
		$move1_1.linear_velocity=Vector2.ZERO
		$move3_1.linear_velocity=Vector2.ZERO
		$move3_2.linear_velocity=Vector2.ZERO
		$move3_3.linear_velocity=Vector2.ZERO
		$move3_2.angular_velocity=0
		$move3_3.angular_velocity=0
		$move3_41.linear_velocity = Vector2.ZERO
		$move3_42.linear_velocity = Vector2.ZERO
		$move3_43.linear_velocity = Vector2.ZERO
		$move3_44.linear_velocity = Vector2.ZERO
		$move3_45.linear_velocity = Vector2.ZERO
		$move3_46.linear_velocity = Vector2.ZERO
		$move3_41.angular_velocity= 0
		$move3_43.angular_velocity= 0
		$move3_44.angular_velocity= 0
		$move3_46.angular_velocity= 0
		$move4_1.linear_velocity = Vector2.ZERO
		$move4_2.linear_velocity = Vector2.ZERO
		$move4_8.linear_velocity = Vector2.ZERO
		$move4_3.linear_velocity = Vector2.ZERO
		$move4_4.linear_velocity = Vector2.ZERO
		$move4_5.linear_velocity = Vector2.ZERO
		$move4_6.linear_velocity = Vector2.ZERO
		$move4_7.linear_velocity = Vector2.ZERO
		$move9.linear_velocity = Vector2.ZERO
	elif checkpoint == $Checkpoint1:
		$move1.linear_velocity=Vector2.ZERO
		$move1_1.linear_velocity=Vector2.ZERO
	elif checkpoint == $Checkpoint2:
		
		#-----
		$move3_1.linear_velocity=Vector2(200,0)
		$move3_2.linear_velocity=Vector2(200,0)
		$move3_3.linear_velocity=Vector2(200,0)
		$move3_2.angular_velocity=2.
		$move3_3.angular_velocity=-2.
		$move3_41.linear_velocity = Vector2.ZERO
		$move3_42.linear_velocity = Vector2.ZERO
		$move3_43.linear_velocity = Vector2.ZERO
		$move3_44.linear_velocity = Vector2.ZERO
		$move3_45.linear_velocity = Vector2.ZERO
		$move3_46.linear_velocity = Vector2.ZERO
		$move3_41.angular_velocity= 3
		$move3_43.angular_velocity= -3
		$move3_44.angular_velocity= 3
		$move3_46.angular_velocity= -3
		set_physics_process(true)
	elif checkpoint == $Checkpoint3:
		$move3_1.linear_velocity=Vector2.ZERO
		$move3_2.linear_velocity=Vector2.ZERO
		$move3_3.linear_velocity=Vector2.ZERO
		$move3_2.angular_velocity=0
		$move3_3.angular_velocity=0
		$move3_41.linear_velocity = Vector2.ZERO
		$move3_42.linear_velocity = Vector2.ZERO
		$move3_43.linear_velocity = Vector2.ZERO
		$move3_44.linear_velocity = Vector2.ZERO
		$move3_45.linear_velocity = Vector2.ZERO
		$move3_46.linear_velocity = Vector2.ZERO
		$move3_41.angular_velocity= 0
		$move3_43.angular_velocity= 0
		$move3_44.angular_velocity= 0
		$move3_46.angular_velocity= 0
		set_physics_process(false)
		#----
		$move4_1.linear_velocity = Vector2(0, 250)
		$move4_2.linear_velocity = Vector2(0, 250)
		$move4_8.linear_velocity = Vector2(0, 250)
		$move4_3.linear_velocity = Vector2(200, 0)
		$move4_4.linear_velocity = Vector2(200, 0)
		$move4_5.linear_velocity = Vector2(200, 0)
		$move4_6.linear_velocity = Vector2(-150, 150)
		$move4_7.linear_velocity = Vector2(-150, 150)
	elif checkpoint == $Checkpoint4:
		$move4_1.linear_velocity = Vector2.ZERO
		$move4_2.linear_velocity = Vector2.ZERO
		$move4_8.linear_velocity = Vector2.ZERO
		$move4_3.linear_velocity = Vector2.ZERO
		$move4_4.linear_velocity = Vector2.ZERO
		$move4_5.linear_velocity = Vector2.ZERO
		$move4_6.linear_velocity = Vector2.ZERO
		$move4_7.linear_velocity = Vector2.ZERO
	elif checkpoint == $Checkpoint9:
		$move9.linear_velocity = Vector2(-1000, 0)

	reset_to_checkpoint(checkpoint)

var two_moving = ["move3_41","move3_42","move3_43","move3_44","move3_45","move3_46"]
func _physics_process(delta):
	if get_parent().current_checkpoint == $Checkpoint2: # we are on checkpoint 2
		var Ppos : Vector2= get_parent().get_node("Player").global_position
		for i in range(len(two_moving)):
			var obj = get_node(two_moving[i])
			var target_rot = (Ppos-obj.global_position).angle()
			var curr_rot = atan2(obj.linear_velocity.y, obj.linear_velocity.x)
			var rotation_factor = .55
			var speed = 350
			if i > 3:
				rotation_factor = 0.7
				speed = 700
			var rot = rotate_toward(curr_rot, target_rot, rotation_factor * delta)
			obj.linear_velocity = speed * Vector2(cos(rot), sin(rot))
			# else:
			# 	obj.linear_velocity += 300 * Vector2(sin(rot), -cos(rot)) * delta
			# if obj.linear_velocity.length() > 800:
			# 	obj.linear_velocity = 800 * obj.linear_velocity.normalized()
			# obj.linear_velocity += 200 * (Ppos - obj.global_position).normalized() * delta
