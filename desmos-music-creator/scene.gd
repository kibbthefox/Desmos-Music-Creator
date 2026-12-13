extends Node2D

var notes:Array = []
var location:Array
var bar = 1
var voice = 1

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("lc") and get_global_mouse_position().x >= 64 and get_global_mouse_position().y >= 60:
		location = [int(floor((get_global_mouse_position().x - 64)/68)),int(floor((get_global_mouse_position().y- 60)/49))]
		if notes.has([voice,bar,location]):
			notes.erase([voice,bar,location])
			print(notes)
			$Note.delete([voice,bar,location])
		elif notes.has([voice,bar,location]) == false:
			notes.append([voice,bar,location])
			print(notes)
			$Note.create([voice,bar,location])
