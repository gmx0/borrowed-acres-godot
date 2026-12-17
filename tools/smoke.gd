extends SceneTree

var game
var failed := false

func _initialize():
	call_deferred("run")

func press(code: Key, times := 1):
	for i in times:
		var e := InputEventKey.new()
		e.keycode=code; e.physical_keycode=code; e.pressed=true
		root.push_input(e)

func check(value: bool, message: String):
	if not value:
		failed=true
		push_error(message)

func run():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	press(KEY_D,2); press(KEY_E)
	check(not game.key and not game.seed,"Alba must not lend the rig without the tray")
	press(KEY_R)
	press(KEY_W); press(KEY_D,5)
	check(game.cell==Vector2i(7,2) and not game.driving,"Narrow gap is open on foot")
	press(KEY_R)
	press(KEY_E); press(KEY_D,2); press(KEY_E)
	check(game.key and not game.seed,"Tray handoff must unlock the gate")
	press(KEY_S,3); press(KEY_E)
	check(game.driving and game.cell==Vector2i(3,6),"Tractor can be borrowed")
	press(KEY_W,4); press(KEY_D,3)
	check(game.cell==Vector2i(5,2) and "won't fit" in game.note,"Narrow gate must reject rig")
	press(KEY_A); press(KEY_S,4); press(KEY_D,4)
	check(game.cell==Vector2i(8,6),"Wide gate must admit rig")
	press(KEY_W); press(KEY_D)
	check(game.planted.is_empty(),"Driving with the implement raised must not seed")
	press(KEY_A); press(KEY_SPACE)
	press(KEY_D,7)
	check(game.planted.size()==7 and game.loaded.is_empty(),"First band must plant, not harvest")
	press(KEY_D); press(KEY_S,3); press(KEY_A,8)
	check(game.planted.size()==14 and game.loaded.is_empty(),"Both bands seeded before harvesting")
	press(KEY_D,8); press(KEY_W,3); press(KEY_A,8)
	check(game.loaded.size()==14 and not game.work,"All swaths harvested; implement should lift")
	press(KEY_S); press(KEY_A,5); press(KEY_E)
	check(game.won,"Loaded trailer must reach dispatch")
	press(KEY_R)
	check(not game.won and not game.key and not game.driving and game.cell==game.START and game.planted.is_empty() and game.loaded.is_empty(),"Restart must restore the initial game")
	if not failed: print("BORROWED ACRES PASSED: tray gate, foot versus rig, two bands, return, restart")
	quit(1 if failed else 0)
