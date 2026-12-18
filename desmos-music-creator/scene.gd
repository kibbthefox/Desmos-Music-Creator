extends Node2D

var location:Array
var screen:bool = false
var exporthelp = ["","","","","","","",""]
var funchelp = ["f","g","j","k","l","m","p","q"]
const pitch:Array = [1,1.0595,1.1225,1.1892,1.2599,1.3348,1.4142,1.4983,1.5874,1.6818,1.7818,1.8877,]
var starthelp
var exhelp2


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
		elif G.notes.has([4,G.bar,G.oct,location]):
			remove([4,G.bar,G.oct,location])
		elif G.notes.has([5,G.bar,G.oct,location]):
			remove([5,G.bar,G.oct,location])
		elif G.notes.has([6,G.bar,G.oct,location]):
			remove([6,G.bar,G.oct,location])
		elif G.notes.has([7,G.bar,G.oct,location]):
			remove([7,G.bar,G.oct,location])
		else:
			if G.notes.filter(func(items): return items[1] == G.bar and items[3][0] == location[0]).size() > 7:
				limit()
			else:
				add([G.notes.filter(func(items): return items[1] == G.bar and items[3][0] == location[0]).size(),G.bar,G.oct,location])
	if G.notes.map(func(items): return items[1]).size() > 0:
		$Buttons/length.text = "Length: "+str(G.notes.map(func(items): return items[1]).max())
		$export/length.text = "Set the b variable to 0 to "+str(G.notes.map(func(items): return items[1]).max())
	else:
		$Buttons/length.text = "Length: 0"
		$export/length.text = "There are no notes to export"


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


func export() -> void:
	exporthelp = ["","","","","","","",""]
	for r in 8:
		exhelp2 = G.notes.filter(func(items): return items[0] == r)
		for i in exhelp2.size():
			if exhelp2[i][0] == r:
				if i == 0:
					starthelp = ""
				else:
					starthelp = ","
				exporthelp[r] += starthelp+str((exhelp2[i][1] - 1) * 16 + exhelp2[i][3][0])+"\\le x<" \
				+str((exhelp2[i][1] - 1) * 16 + exhelp2[i][3][0]+1)+":" \
				+str(2 ** (exhelp2[i][2] - 4)*pitch[-1 * exhelp2[i][3][1] + 11])
	$export/exportedtext.text = "b = 0"
	for i in 8:
		if exporthelp[i] !="":
			$export/exportedtext.text += "
"+funchelp[i]+"\\left(x\\right)=\\left\\{"+exporthelp[i]+"\\right\\}
\\operatorname{tone}("+funchelp[i]+"\\left(b\\right)*261.63)"
	$export/exportedtext.text += "
x = b"
	print(G.notes)


func _on_exportpopup_pressed() -> void:
	export()
	$export.move_to_front()
	screen = false
	$export.visible = true
	$fadebg.visible = true
