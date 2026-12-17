extends Node2D

var location:Array
var screen:bool = false
var exporthelp = ""
const pitch:Array = [1,1.0595,1.1225,1.1892,1.2599,1.3348,1.4142,1.4983,1.5874,1.6818,1.7818,1.8877,]
var starthelp
var monohelp


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("lc") and get_global_mouse_position().x >= 64 \
	and get_global_mouse_position().y >= 60 and screen == true:
		location = [int(floor((get_global_mouse_position().x - 64)/68)),int(floor((get_global_mouse_position().y- 60)/49))]
		if G.notes.has([0,G.bar,G.oct,location]):
			remove([0,G.bar,G.oct,location])
		elif G.notes.has([1,G.bar,G.oct,location]):
			remove([1,G.bar,G.oct,location])
		elif G.notes.has([2,G.bar,G.oct,location]):
			remove([2,G.bar,G.oct,location])
		elif G.notes.has([3,G.bar,G.oct,location]):
			remove([3,G.bar,G.oct,location])
		else:
			monohelp = G.notes.filter(func(items): return items[1] == G.bar and items[3][0] == location[0]).size()
			if monohelp > 3:
				limit()
			else:
				add([monohelp,G.bar,G.oct,location])


func limit():
	pass

func add(note):
	G.notes.append(note)
	$Note.create(note)
	
func remove(note):
	G.notes.erase(note)
	$Note.delete(note)


func _on_bar_pressed(change:int) -> void:
	G.bar += change
	if G.bar < 1:
		G.bar = 1
	if G.bar > 1000:
		G.bar = 1000
	$Buttons/Bar.text = "Bar: "+str(G.bar)


func _on_octave_pressed(change: int) -> void:
	G.oct += change
	if G.oct < 0:
		G.oct = 0
	if G.oct > 9:
		G.oct = 9
	$oct.text = "C"+str(G.oct)
	$Buttons/Oct.text = "Oct: "+str(G.oct)


func _on_start_pressed() -> void:
	screen = true
	$export.visible = false
	$start.visible = false
	$fadebg.visible = false


func _on_export_pressed() -> void:
	exporthelp = ""
	for i in G.notes.size():
		if G.notes[i][0] == 1:
			if i == 0:
				starthelp = ""
			else:
				starthelp = ","
			exporthelp += starthelp+str((G.notes[i][1] - 1) * 16 + G.notes[i][3][0])+"\\le x<" \
			+str((G.notes[i][1] - 1) * 16 + G.notes[i][3][0]+1)+":" \
			+str(2 ** (G.notes[i][2] - 4)*pitch[-1 * G.notes[i][3][1] + 11])
	$export/exportedtext.text = "f\\left(x\\right)=\\left\\{"+exporthelp+"\\right\\}
	\\operatorname{tone}(f\\left(b\\right)*261.63)
	b = 0
	x = b"

func _on_exportpopup_pressed() -> void:
	$export.move_to_front()
	screen = false
	$export.visible = true
	$fadebg.visible = true
