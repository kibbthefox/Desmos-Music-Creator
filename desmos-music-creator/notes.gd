extends Sprite2D

var id:Array

func create(note):
	var clone = self.duplicate()
	clone.id = note
	clone.add_to_group(str(note))
	get_parent().add_child(clone)
	clone.position = Vector2(note[3][0] * 68.0 + 98.0,note[3][1] * 49.0 + 84.5)
	clone.z_index = 1


func delete(note):
	get_tree().call_group(str(note), "queue_free")


func _process(_delta: float) -> void:
	for i in G.notes.size():
		for notes in get_tree().get_nodes_in_group(str(G.notes[i])):
			notes.modulate.h = $"..".h
			if G.notes[i][3][0] == $"..".indicatorstep and $"../indicator".visible == true:
				notes.modulate.s = 0.3
			else:
				notes.modulate.s = 1.0
		if G.notes[i][1] == G.bar and G.notes[i][2] == G.oct:
			get_tree().set_group(str(G.notes[i]),"visible",true)
		else:
			get_tree().set_group(str(G.notes[i]),"visible",false)
		if G.notes[i][0] == G.voice:
			get_tree().set_group(str(G.notes[i]),"self_modulate",Color(1, 1, 1, 1))
		else:
			get_tree().set_group(str(G.notes[i]),"self_modulate",Color(1, 1, 1, 0.3))
