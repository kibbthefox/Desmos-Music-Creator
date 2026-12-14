extends Node2D

var location:Array
var started:bool = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("lc") and get_global_mouse_position().x >= 64 \
	and get_global_mouse_position().y >= 60 and started == true:
		location = [int(floor((get_global_mouse_position().x - 64)/68)),int(floor((get_global_mouse_position().y- 60)/49))]
		if G.notes.has([G.voice,G.bar,G.oct,location]):
			G.notes.erase([G.voice,G.bar,G.oct,location])
			$Note.delete([G.voice,G.bar,G.oct,location])
		elif G.notes.has([G.voice,G.bar,G.oct,location]) == false:
			G.notes.append([G.voice,G.bar,G.oct,location])
			$Note.create([G.voice,G.bar,G.oct,location])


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


func _on_inst_pressed(voice: int) -> void:
	G.voice = voice
	$Buttons/Inst.text = "Inst: "+str(voice)


func _on_start_pressed() -> void:
	started = true
	$start.visible = false
	$fadebg.visible = false
