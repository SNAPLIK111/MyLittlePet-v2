extends Node3D
var stats = [85.0,85.0,85.0,85.0,85.0]
var coins = 100
var xp = 0
var decor: Node3D
var feedback = ""
var jump = 0.0
var game_target = 0
var game_round = 0
var game_score = 0
var profiles = {}
var pet = 0
var room = 0
var bars = []
var dragon: Node3D
var picture: Sprite3D
var floor_mesh: MeshInstance3D
var info: Label
var action_box: VBoxContainer
var tick = 0.0
var phase = 0.0
var sleeping = false
var names = ["Сытость", "Жажда", "Чистота", "Настроение", "Энергия"]
var rooms = ["Гостиная", "Кухня", "Ванная", "Спальня", "Настройки", "Магазин", "Мини-игра"]
func ball(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var m = MeshInstance3D.new()
	var mesh = SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	m.mesh = mesh
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	m.material_override = mat
	parent.add_child(m)
	m.position = pos
	m.scale = size
	return m
func _ready():
	load_game()
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("b8d7dc")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.7
	add_child(env)
	var camera = Camera3D.new()
	add_child(camera)
	camera.position = Vector3(0,2.4,6.8)
	camera.look_at(Vector3(0,1.4,0))
	camera.current = true
	var light = DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees = Vector3(-45,-30,0)
	light.shadow_enabled = true
	floor_mesh = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(30,30)
	floor_mesh.mesh = plane
	floor_mesh.material_override = StandardMaterial3D.new()
	add_child(floor_mesh)
	dragon = Node3D.new()
	add_child(dragon)
	var green = Color("72c9a0")
	ball(dragon,Vector3(0,0.8,0),Vector3(1.3,1.5,1.1),green)
	ball(dragon,Vector3(0,1.85,0.05),Vector3(1.65,1.4,1.3),green)
	ball(dragon,Vector3(0,0.85,0.48),Vector3(0.85,1.0,0.35),Color("f4dfad"))
	ball(dragon,Vector3(0,1.55,0.65),Vector3(0.85,0.45,0.55),Color("a9e3b5"))
	for s in [-1,1]:
		ball(dragon,Vector3(s*0.39,1.99,0.59),Vector3(0.46,0.55,0.22),Color.WHITE)
		ball(dragon,Vector3(s*0.39,1.98,0.70),Vector3(0.25,0.34,0.13),Color("243544"))
		ball(dragon,Vector3(s*0.35,2.07,0.76),Vector3(0.09,0.09,0.06),Color.WHITE)
		ball(dragon,Vector3(s*0.47,2.48,0),Vector3(0.24,0.6,0.26),Color("f4dfad"))
		ball(dragon,Vector3(s*0.63,0.73,0.25),Vector3(0.42,0.65,0.43),green)
		ball(dragon,Vector3(s*0.43,0.23,0.35),Vector3(0.65,0.43,0.72),green)
		var wing = ball(dragon,Vector3(s*0.85,1.2,-0.36),Vector3(0.8,1.05,0.18),Color("4da99d"))
		wing.rotation_degrees.z = -s*35
	ball(dragon,Vector3(0,0.42,-0.8),Vector3(0.55,0.5,1.6),green)
	picture = Sprite3D.new()
	picture.texture = preload("res://assets/kuromi.webp")
	picture.pixel_size = 0.0045
	picture.position = Vector3(0,1.35,0)
	picture.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(picture)
	var layer = CanvasLayer.new()
	add_child(layer)
	var root = Control.new()
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var top = VBoxContainer.new()
	root.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 16
	top.offset_right = -16
	top.offset_top = 12
	info = Label.new()
	top.add_child(info)
	info.add_theme_font_size_override("font_size",24)
	for n in names:
		var row = HBoxContainer.new()
		top.add_child(row)
		var label = Label.new()
		label.text = n
		label.custom_minimum_size.x = 130
		row.add_child(label)
		var bar = ProgressBar.new()
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.custom_minimum_size.y = 22
		row.add_child(bar)
		bars.append(bar)
	decor = Node3D.new()
	add_child(decor)
	var bottom = VBoxContainer.new()
	root.add_child(bottom)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top = -300
	bottom.offset_left = 12
	bottom.offset_right = -12
	bottom.offset_bottom = -12
	action_box = VBoxContainer.new()
	bottom.add_child(action_box)
	var nav = HBoxContainer.new()
	bottom.add_child(nav)
	for i in range(5):
		make_button(nav, ["Дом","Еда","Ванна","Сон","⚙"][i],func(): change_room(i))
	var extra = HBoxContainer.new()
	bottom.add_child(extra)
	make_button(extra,"Магазин",func(): change_room(5))
	make_button(extra,"Мини-игры",func(): start_game())
	change_room(0)
func make_button(parent, title, callback):
	var b = Button.new()
	b.text = title
	b.custom_minimum_size.y = 48
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(b)
	b.pressed.connect(callback)
func change_room(i):
	room = i
	sleeping = false
	for c in action_box.get_children():
		action_box.remove_child(c)
		c.queue_free()
	floor_mesh.material_override.albedo_color = [Color("d5bba4"),Color("e9cf9c"),Color("a9d8e6"),Color("aaa5d4"),Color("c3c6d0"),Color("e8c1d9"),Color("b8d7a8")][i]
	build_room(i)
	match i:
		0:
			make_button(action_box,"Поиграть",func(): care(3,20,0))
			make_button(action_box,"Погладить",func(): care(3,8,0))
		1:
			make_button(action_box,"Яблоко · 5 монет",func(): care(0,25,5))
			make_button(action_box,"Вода · бесплатно",func(): care(1,30,0))
			make_button(action_box,"Суп · 12 монет",func(): care(0,55,12))
		2:
			make_button(action_box,"Искупать",func(): care(2,35,0))
			make_button(action_box,"Почистить зубы",func(): care(2,15,0))
			make_button(action_box,"Туалет",func(): care(2,10,0))
		3:
			make_button(action_box,"Спать / проснуться",func(): toggle_sleep())
		4:
			make_button(action_box,"Драко (3D)",func(): select_pet(0))
			make_button(action_box,"Куроми (2D)",func(): select_pet(1))
		5:
			make_button(action_box,"Лакомство · 20 монет",func(): care(3,50,20))
			make_button(action_box,"Энергетический перекус · 15",func(): care(4,25,15))
		6:
			show_game()
	refresh()
func select_pet(i):
	if pet == i: return
	profiles[str(pet)] = {"stats":stats.duplicate(),"coins":coins,"xp":xp}
	pet = i
	var profile = profiles.get(str(i),{})
	stats = profile.get("stats",[85.0,85.0,85.0,85.0,85.0]).duplicate()
	coins = int(profile.get("coins",100))
	xp = int(profile.get("xp",0))
	refresh()
	save_game()
func care(i, amount, cost):
	if coins < cost:
		feedback = "Не хватает монет"
		refresh()
		return
	coins -= cost
	stats[i] = minf(100,stats[i]+amount)
	xp += 2
	jump = 0.5
	feedback = "Отлично! +2 опыта"
	refresh()
	save_game()
func refresh():
	dragon.visible = pet == 0
	picture.visible = pet == 1
	info.text = ["Драко","Куроми"][pet]+" · "+rooms[room]+" · "+str(coins)+" монет\nУровень "+str(1+int(xp/50))+" · "+feedback
	for i in range(5): bars[i].value = stats[i]
func _process(delta):
	phase += delta
	jump = maxf(0,jump-delta)
	dragon.position.y = sin(phase*2)*0.035 + sin(jump*PI*2)*0.25
	dragon.rotation.z = lerpf(dragon.rotation.z, 0.22 if sleeping else 0.0, minf(delta*5,1))
	picture.position.y = 1.35+sin(phase*2)*0.035
	tick += delta
	if tick >= 5:
		tick = 0
		for i in range(5): stats[i] = maxf(0,stats[i]-0.15)
		if sleeping: stats[4] = minf(100,stats[4]+4)
		refresh()
		save_game()
func save_game():
	var f = FileAccess.open("user://pet.json",FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"stats":stats,"coins":coins,"pet":pet,"xp":xp,"profiles":profiles}))
func load_game():
	if not FileAccess.file_exists("user://pet.json"): return
	var data = JSON.parse_string(FileAccess.get_file_as_string("user://pet.json"))
	if data is Dictionary:
		stats = data.get("stats",stats)
		coins = int(data.get("coins",coins))
		pet = clampi(int(data.get("pet",0)),0,1)
		xp = int(data.get("xp",0))
		profiles = data.get("profiles",{})

func block(pos: Vector3, size: Vector3, color: Color):
	var m = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = size
	m.mesh = mesh
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	m.material_override = mat
	decor.add_child(m)
	m.position = pos
	return m
func build_room(i):
	for c in decor.get_children():
		decor.remove_child(c)
		c.queue_free()
	var palette = ["e6c6b4","f5e1b5","b8e3e7","bcb9e5","d5d9e3","efd0e2","c5e1b7"]
	block(Vector3(0,2,-2.5),Vector3(9,4,0.2),Color(palette[i]))
	block(Vector3(0,0.12,-2.32),Vector3(9,0.22,0.12),Color("fff2dc"))
	block(Vector3(-1.5,2.4,-2.35),Vector3(1.3,1.3,0.12),Color("fff7e6"))
	block(Vector3(-1.5,2.4,-2.25),Vector3(1.1,1.1,0.08),Color("89c9e8"))
	match i:
		0:
			block(Vector3(1.5,0.45,-1.7),Vector3(2,0.7,0.8),Color("b67f91"))
			block(Vector3(1.5,0.95,-2),Vector3(2,0.8,0.3),Color("b67f91"))
			ball(decor,Vector3(-1.4,0.28,0),Vector3(0.55,0.55,0.55),Color("efb54b"))
		1:
			block(Vector3(1.5,1,-1.7),Vector3(1,2,0.8),Color("f6f7f4"))
			block(Vector3(1.15,1.3,-1.24),Vector3(0.07,0.4,0.08),Color("667788"))
			block(Vector3(-1.6,0.5,-1.7),Vector3(1.5,1,0.8),Color("bb8b63"))
		2:
			block(Vector3(1.4,0.35,-1.5),Vector3(1.8,0.65,0.9),Color("ffffff"))
			block(Vector3(1.4,0.7,-1.5),Vector3(1.5,0.08,0.65),Color("78cce6"))
		3:
			block(Vector3(1.3,0.35,-1.5),Vector3(1.6,0.6,1.5),Color("8a79ba"))
			block(Vector3(1.3,0.7,-1.5),Vector3(1.55,0.2,1.4),Color("e7d8ff"))
			ball(decor,Vector3(1.3,0.88,-1.95),Vector3(1.1,0.25,0.45),Color.WHITE)
		5:
			for j in range(3):
				block(Vector3(1.5,0.5+j*0.55,-1.8),Vector3(1.5,0.12,0.6),Color("a16c80"))
				ball(decor,Vector3(1.5,0.75+j*0.55,-1.8),Vector3(0.4,0.4,0.4),Color("f2b34e"))
func toggle_sleep():
	sleeping = not sleeping
	feedback = "Спит..." if sleeping else "Доброе утро!"
	refresh()
func start_game():
	game_round = 0
	game_score = 0
	change_room(6)
func show_game():
	game_target = randi_range(0,2)
	var l = Label.new()
	l.text = "Найди цвет: " + ["Красный","Зелёный","Синий"][game_target] + " · " + str(game_round+1) + "/5"
	action_box.add_child(l)
	var row = HBoxContainer.new()
	action_box.add_child(row)
	for j in range(3):
		make_button(row,["Красный","Зелёный","Синий"][j],func(): game_answer(j))
func game_answer(j):
	if j == game_target: game_score += 1
	game_round += 1
	if game_round >= 5:
		coins += game_score*5
		xp += game_score*3
		stats[3] = minf(100,stats[3]+15)
		feedback = "Выигрыш: "+str(game_score*5)+" монет"
		change_room(0)
		save_game()
	else:
		change_room(6)
