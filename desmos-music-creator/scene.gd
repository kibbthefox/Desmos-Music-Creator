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
@onready var voicepath = get_tree().root.get_node("scene").get_node("voices")
var lastpitch = [0,0,0,0,0,0,0,0]
var indicatorstep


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
					if location[0] <= 15 and location[1] <= 11:
						remove([G.voice,G.bar,r,[location[0],i]])
						changed.erase(location)
		if voicehelp == 0 and not changed.has(location):
			if location[0] <= 15 and location[1] <= 11:
				add([G.voice,G.bar,G.oct,location])
				changed.append(location)
		print(G.notes)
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
	indicatorupdate()


func _on_octave_pressed(change: int) -> void:
	G.oct += change
	if G.oct < 0:
		G.oct = 0
	if G.oct > 8:
		G.oct = 8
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
	$Buttons/Voice.text = "Voice: "+str(voice)


func _on_wave_pressed() -> void:
	$Buttons/WaveChoose.visible = true
	$Buttons/WaveChoose/select.position = waveselecthelp[wave[G.voice]]


func _on_waveselect_pressed(wavechosen: int) -> void:
	wave[G.voice] = wavechosen
	voicepath.get_node(str(G.voice)).stream = load("res://Assets/audio/"+str(wave[G.voice])+".mp3")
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
		for i in 8:
			voicepath.get_node(str(i)).stop()
		$Buttons/play.icon = load("res://Assets/play.png")


func _on_go_to_start_pressed() -> void:
	if bar != 1:
		bar -= 1
	step = 0
	time = 0
	indicatorupdate()


func _physics_process(_delta: float) -> void:
	if play == true:
		if time == 0:
			playnote()
		time += 1
		if time > 15:
			time = 0
			step += 1
			if step == 16:
				step = 0
				if G.notes.map(func(items): return items[1]).max() != null:
					if bar > G.notes.map(func(items): return items[1]).max() - 1:
						bar = 1
					else:
						bar += 1
				else:
					bar = 1


func playnote():
	indicatorupdate()
	for i in G.notes.filter(func(items): return items[1] == bar and items[3][0] == step).size():
		if voicepath.get_node(str(G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][0])).is_playing():
			if pitch[G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][3][1] * -1 + 11] * \
			(2.0 ** (G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][2] - 4)) != \
			lastpitch[G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][0]]:
				voicepath.get_node(str(G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][0])).stop()
				voicepath.get_node(str(G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][0])).play()
			lastpitch[G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][0]] = \
			pitch[G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][3][1] * -1 + 11] * \
			(2.0 ** (G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][2] - 4))
			voicepath.get_node(str(G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][0])).pitch_scale = \
			pitch[G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][3][1] * -1 + 11] * \
			(2.0 ** (G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][2] - 4))
		else:
			voicepath.get_node(str(G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][0])).pitch_scale = \
			pitch[G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][3][1] * -1 + 11] * \
			(2.0 ** (G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][2] - 4))
			lastpitch[G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][0]] = \
			pitch[G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][3][1] * -1 + 11] * \
			(2.0 ** (G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][2] - 4))
			voicepath.get_node(str(G.notes.filter(func(items): return items[1] == bar and items[3][0] == step)[i][0])).play()
	for i in 8:
		if not G.notes.filter(func(items): return items[1] == bar and items[3][0] == step).map(func(items): return items[0]).has(i):
			voicepath.get_node(str(i)).stop()
	#print(G.notes.filter(func(items): return items[1] == bar and items[3][0] == step).map(func(items): return items[0]))


func indicatorupdate():
	$Buttons/Pos.text = str(bar)+":"+str(step + 1)
	$indicator.position.x = 98.0 + 68.0*step
	if bar == G.bar:
		$indicator.visible = true
	else:
		$indicator.visible = false
	indicatorstep = step
