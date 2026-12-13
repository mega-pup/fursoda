extends Node2D
const mp = preload("uid://btssid45oa1bf")
@onready var pontuation: Label = $pontuation
@onready var ctoc: Timer = $ctoc
@onready var timer: Label = $timer
@onready var go: AnimatedSprite2D = $"321go"
@onready var start: Timer = $start
@onready var icons_container: HBoxContainer = $icons/HBoxContainer
const icon_scene = preload("uid://d1p08exoutui1")
@onready var pour: AudioStreamPlayer2D = $cup/pour
@onready var meow: AudioStreamPlayer2D = $meow
@onready var yippe: AudioStreamPlayer2D = $yippe
@onready var drinking: AudioStreamPlayer2D = $drinking
@onready var right_wrong: AudioStreamPlayer2D = $right_wrong


var sounds = ["res://assets/sounds_musics/sound_effects/beeeh.mp3", "res://assets/sounds_musics/sound_effects/ding ding.mp3", \
"res://assets/sounds_musics/sound_effects/drinking.mp3", "res://assets/sounds_musics/sound_effects/meow.mp3", \
"res://assets/sounds_musics/sound_effects/mew.mp3", \
"res://assets/sounds_musics/sound_effects/pour.mp3", \
"res://assets/sounds_musics/sound_effects/wompwomp.mp3", "res://assets/sounds_musics/sound_effects/yippee.mp3"]

@onready var cup = $cup
@onready var machine = $machine
@onready var machine_row = $machine/HBoxContainer
var positions = []
var machines = []
var cur_ind = 0
var start_time = 25
var can_play = false
var time = 4

func add_machines(ind):
	var new_part = mp.instantiate()
	var cn = Control.new()
	machine_row.add_child(cn)
	cn.add_child(new_part)
	new_part.add_data(ind)

func timer_ctoc():
	if cupD.clients == 10:
		start_time = 15
	elif cupD.clients == 20:
		start_time = 10
	elif cupD.clients == 30:
		start_time = 5
	elif cupD.clients == 50:
		start_time = 4
	ctoc.wait_time = start_time
	ctoc.start()

func get_markers():
	var children = machine_row.get_children()
	for i in children:
		var beyond_control = i.get_child(0)
		var marker = beyond_control.get_child(3)
		machines.append(beyond_control)
		positions.append(marker.global_position)
	#print(positions.size())

func set_cup():
	cup.global_position = positions[0]
	cur_ind = 0

func move_cup(value : int):
	cur_ind += value
	if cur_ind < 0:
		cur_ind = 5
	elif cur_ind > 5:
		cur_ind = 0
	cur_ind = clampi(cur_ind,0,(positions.size()-1))
	cup.global_position = positions[cur_ind]
func points(grade):
	var toadd = grade * 35
	match grade:
		-1:
			right_wrong.stream = load(sounds[0])
			right_wrong.play()
		1:
			right_wrong.stream = load(sounds[1])
			right_wrong.play()
		2:
			right_wrong.stream = load(sounds[1])
			right_wrong.play()
			yippe.play()
	if grade > 0:
		timer_ctoc()
	cupD.points += toadd
	pontuation.text = str(cupD.points)
	if cupD.points < 0:
		lost()

func fill_cup():
	if cupD.flavors.size() < 6:
		var machine_name = machines[cur_ind].data.data_name
		var flavor_value = machineD.drinks_values.get(machine_name)
		cupD.flavors.append(flavor_value)
		print(cupD.flavors)
		var new_icon = icon_scene.instantiate()
		icons_container.add_child(new_icon)
		new_icon.get_child(0).frame = flavor_value
		pour.play()
	else:
		print("cup_filled")
		points(-0.5)
		cupD.flavors = []
		for i in icons_container.get_children():
			i.queue_free()
	
		

func send_cup():
	var cupp = cupD.flavors
	sigs.cup_done.emit(cupp)
	cupD.flavors = []
	cupD.clients += 1
	
	for i in icons_container.get_children():
		i.queue_free()
	

	meow.play()
	drinking.play()

func _unhandled_input(_event: InputEvent) -> void:
	if can_play == true:
		if Input.is_action_just_pressed("a"):
			move_cup(-1)
		if Input.is_action_just_pressed("d"):
			move_cup(1)
		if Input.is_action_just_pressed("ui_accept"):
			fill_cup()
		if Input.is_action_just_pressed("enter"):
			send_cup()

func _ready() -> void:
	for i in range(machineD.data_path.size()):
		add_machines(i)
	await get_tree().process_frame
	get_markers()
	await get_tree().process_frame
	set_cup()
	start.start()
	start.autostart = true
	
	sigs.job_grade.connect(points)

func _process(delta: float) -> void:
	timer.text = "%2.2f" % ctoc.time_left


func lost() -> void:
	get_tree().change_scene_to_file("res://assets/scenes/lost.tscn")


func _on_start_timeout() -> void:
	if time > 0:
		go.frame = time - 1
		time -= 1
	else:
		go.hide()
		start.stop()
		timer_ctoc()
		can_play = true
