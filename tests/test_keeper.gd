extends SceneTree
var game
func _initialize() -> void:
	run.call_deferred()

func key(code:Key) -> void:
	var input := InputEventKey.new()
	input.keycode = code
	input.pressed = true
	game._input(input)

func run() -> void:
	game = load("res://stories/curfew/Curfew.tscn").instantiate()
	root.add_child(game)
	game.begin()
	game.player.position = Vector3(-5.4,.1,21.67)
	game.player.pivot.rotation.y = .34
	for i in 22: await physics_frame
	key(KEY_E)
	var before:float = game.left
	for i in 12: await physics_frame
	var valid:bool = game.left==before and game.dialogue.current=="start"
	valid = valid and game.action.visible and game.action.parts.has("1")
	valid = valid and game.speech.vertical_alignment==VERTICAL_ALIGNMENT_TOP
	valid = valid and game.director.shop_word.position.y>=game.speech.get_theme_stylebox("normal").content_margin_top+36
	key(KEY_1)
	valid = valid and game.dialogue.current=="route"
	key(KEY_1)
	valid = valid and game.dialogue.current=="route" and not game.speech.text.contains("How do I stop it?")
	key(KEY_E)
	key(KEY_E)
	valid = valid and game.dialogue.current=="copy" and game.dialogue.clue
	for i in 18: await physics_frame
	valid = valid and game.action.visible and game.action.parts.size()==2
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.save_png("res://.godot/shopkeeper.png")
		img.resize(800,450)
		img.save_png("res://.godot/checkkeeper.png")
	key(KEY_E)
	for i in 4: await physics_frame
	valid = valid and game.left<before and game.player.is_physics_processing()
	key(KEY_E)
	valid = valid and game.dialogue.current==""
	game.tape = true
	key(KEY_E)
	valid = valid and game.dialogue.current=="tape"
	key(KEY_E)
	key(KEY_E)
	valid = valid and game.dialogue.current==""
	key(KEY_R)
	valid = valid and not game.dialogue.clue and game.dialogue.current=="" and game.player.is_physics_processing()
	game.player.position = Vector3(-9.65,.04,-34.2)
	key(KEY_E)
	valid = valid and game.state==0
	print("Shopkeeper choices, clock, clue, tape, restart: ",valid)
	quit(0 if valid else 1)
