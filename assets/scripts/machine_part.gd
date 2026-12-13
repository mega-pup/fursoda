extends Node2D
@onready var logo: Sprite2D = $logo
@onready var name_display: RichTextLabel = $name_display
var data
@onready var machine: Sprite2D = $machine

func add_data(index : int = 0):
	var path = str(machineD.data_path[index])
	data = load(path)
	
	logo.texture = data.sign_texture
	machine.self_modulate = data.color
	name_display.self_modulate = data.color
	name_display.text = data.name
