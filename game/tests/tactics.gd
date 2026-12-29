extends SceneTree

# Uma ação por partida. A mesma cena e o mesmo atalho usados com toque.
func _initialize():
	run.call_deferred()

func run():
	var scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	scene.checking = true
	var failures := 0
	var cases := [0,1,30,60,90,120,168,180,210,300,315,330,345,360,375,390,405,420]
	for t in cases:
		scene.change("play")
		var action := "sem intervenção"
		for i in 2100:
			if scene.view.result: break
			if t>0 and i==t:
				action = scene.quick_action()
				if action!="":
					var fast = scene.get_node("Impulso rápido")
					fast.button_down.emit()
					fast.pressed.emit()
			scene.advance()
			if not scene.review.is_empty(): scene.finish_review()
		var expected = "A" if (t>0 and t<=90) or t>=300 else "B"
		if not scene.view.result or scene.view.result.winner!=expected: failures += 1
		print("t=",t," ",action," → ",scene.view.result," fim=",scene.view.tick)
	print(cases.size()," cenários, ",failures," divergências")
	quit(int(failures!=0))
