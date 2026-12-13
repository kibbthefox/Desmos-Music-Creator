extends Node2D

var notes:Array = []

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("lc"):
		for i in 192:
			if get_global_mouse_position():
