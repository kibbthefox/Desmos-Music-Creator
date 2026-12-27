extends Node2D

var location:Array
var screen:bool = false
var exporthelp = ["","","","","","","",""]
var funchelp = ["f","g","j","k","l","m","p","q"]
const pitch = [1,1.0595,1.1225,1.1892,1.2599,1.3348,1.4142,1.4983,1.5874,1.6818,1.7818,1.8877,]
var starthelp
var exhelp2
var voicehelp = 0
var h = 0.5
var wave = [0,0,0,0,0,0,0,0]
var waveselecthelp = [Vector2(670,84), Vector2(714,84), Vector2(758,84), Vector2(802,84)]
var waveequationhelp = ["1,0.8","s,\\frac{0.8}{s^{2}}","s,\\frac{0.55}{s}","t,\\frac{0.45}{t}"]
var changed:Array = []
#song playing 
var bar = 1
var step = 0
var play = false
var time = 0


func _process(_delta: float) -> void:
	$start/popup.modulate.h = h
	$export/popup.modulate.h = h
	$bg.modulate.h = h
	$Buttons/WaveChoose/wavebg.modulate.h = h
	$export/exportedtext.modulate.h = h
	$Buttons/Wave.icon = load("res://Assets/waves/"+str(wave[G.voice])+".png")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("lc"):
		changed.clear()
	if Input.is_action_pressed("lc") and get_global_mouse_position().x >= 64 \
	and get_global_mouse_position().y >= 60 and screen == true and $Buttons/WaveChoose.visible == false:
		location = [int(floor((get_global_mouse_position().x - 64)/68)),int(floor((get_global_mouse_position().y- 60)/49))]
		voicehelp = 0
		for i in 8:
			if i == G.voice:
				if G.notes.has([G.voice,G.bar,G.oct,location]) and not changed.has(location):
					remove([i,G.bar,G.oct,location])
					changed.append(location)
					voicehelp = 1
				else:
					voicehelp = 0
		for i in 12:
			for r in 10:
				if G.notes.has([G.voice,G.bar,r,[location[0],i]]):
					remove([G.voice,G.bar,r,[location[0],i]])
					changed.erase(location)
		if voicehelp == 0 and not changed.has(location):
			add([G.voice,G.bar,G.oct,location])
			changed.append(location)
	if G.notes.map(func(items): return items[1]).size() > 0:
		$export/length.text = "Length: "+str(16*G.notes.map(func(items): return items[1]).max())
	else:
		$export/length.text = "Length: No notes"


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
				+str(2.0 ** (exhelp2[i][2] - 4.0)*pitch[-1 * exhelp2[i][3][1] + 11])
	$export/exportedtext.text = "b = 0"
	for i in 8:
		if exporthelp[i] !="":
			$export/exportedtext.text += "
"+funchelp[i]+"\\left(x\\right)=\\left\\{"+exporthelp[i]+"\\right\\}
\\operatorname{tone}("+funchelp[i]+"\\left(b\\right)\\cdot261.63\\cdot "+waveequationhelp[wave[i]]+")"
	$export/exportedtext.text += "
x = b
s=\\left[1,3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33\\right]
t=\\left[1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33\\right]"


func _on_exportpopup_pressed() -> void:
	export()
	$export.move_to_front()
	screen = false
	$export.visible = true
	$fadebg.visible = true


func _on_color_changed(value:float) -> void:
	h = value


func copy() -> void:
	DisplayServer.clipboard_set($export/exportedtext.text)


func _on_v_pressed(voice: int) -> void:
	G.voice = voice - 1
	$Buttons/Voice.text = "Voice: "+str(G.voice)


func _on_wave_pressed() -> void:
	$Buttons/WaveChoose.visible = true
	$Buttons/WaveChoose/select.position = waveselecthelp[wave[G.voice]]


func _on_waveselect_pressed(wavechosen: int) -> void:
	wave[G.voice] = wavechosen
	$Buttons/WaveChoose.visible = false


func _on_wavecancel_pressed() -> void:
	$Buttons/WaveChoose.visible = false


func _on_play_pressed() -> void:
	if $Buttons/play.icon == load("res://Assets/play.png"):
		play = true
		$Buttons/play.icon = load("res://Assets/pause.png")
	else:
		play = false
		time = 0
		$Buttons/play.icon = load("res://Assets/play.png")


func _on_go_to_start_pressed() -> void:
	if bar != 1:
		bar -= 1
	step = 0
	time = 0
	$Buttons/Pos.text = str(bar)+":"+str(step + 1)


func _physics_process(_delta: float) -> void:
	if play == true:
		if time == 0:
			print(step)
			playnote()
			$Buttons/Pos.text = str(bar)+":"+str(step + 1)
		time += 1
		if time > 15:
			time = 0
			step += 1
			if step == 16:
				step = 0
				bar += 1


func playnote():
	pass
