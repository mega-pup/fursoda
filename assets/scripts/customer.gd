extends Node2D
@onready var tail: Sprite2D = $tail
@onready var base: Sprite2D = $base
@onready var head: AnimatedSprite2D = $head
@onready var mouth: AnimatedSprite2D = $mouth
@onready var pupil: AnimatedSprite2D = $pupil
@onready var hat: Sprite2D = $hat
@onready var piercing: Sprite2D = $piercing
@onready var arms: AnimatedSprite2D = $arms

var order = []
var possibles = [0,1,2,3,4,5]
func make_order():
	order = []
	possibles = [0,1,2,3,4,5]
	var many_drinks = randi_range(1,6)
	for i in range(many_drinks):
		var piece = possibles.pick_random()
		order.append(piece)
		possibles.erase(piece)
		
	print(order)
	print(many_drinks)

func set_skin():
	if order.has(0):
		piercing.show()
	else:
		piercing.hide()
	if order.has(1):
		pupil.frame = 1
		mouth.frame = 1
	else:
		pupil.frame = 0
		mouth.frame = 0
	if order.has(2):
		arms.frame = 1
	else:
		arms.frame = 0
	if order.has(3):
		head.frame = 1
	else:
		head.frame = 0
	if order.has(4):
		tail.hide()
	else:
		tail.show()
	if order.has(5):
		hat.show()
	else:
		hat.hide()

func check_stuff(cup):
	var right = 0
	var final_grade = 0
	
	for i in cup:
		if order.has(i):
			right += 1
		else:
			right -= 1
	print(right)
	
	if right == order.size():
		final_grade = 2
	elif right >= ceili(order.size() / 2.0):
		final_grade = 1
	else:
		final_grade = -1
	
	
	
	sigs.job_grade.emit(final_grade)
	print("nota final: ",final_grade)

func receive_order(cup):
	check_stuff(cup)
	if is_inside_tree():
		await get_tree().process_frame
	make_order()
	if is_inside_tree():
		await get_tree().process_frame
	set_skin()


func _ready() -> void:
	make_order()
	await get_tree().process_frame
	set_skin()
	sigs.cup_done.connect(receive_order)
	
