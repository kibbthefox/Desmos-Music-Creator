extends Sprite2D

var id:Array
var notes:Array = []

func create(note):
	notes.append(note)
	var clone = self.duplicate()
	clone.id = note
	clone.add_to_group(str(note))
	get_parent().add_child(clone)
	clone.position = Vector2(note[2][0] * 68.0 + 98.0,note[2][1] * 48.0 + 84.5)

func delete(note):
	notes.erase(note)
	get_tree().call_group(str(note), "queue_free")
