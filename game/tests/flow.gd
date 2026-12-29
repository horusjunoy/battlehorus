
extends RefCounted

static func capture(root, title):
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_viewport().get_texture().get_image().save_png("user://"+title+".png")

static func click(root, at: Vector2):
	for down in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = at
		event.global_position = at
		root.get_viewport().push_input(event,true)

static func run(root):
	var tree = root.get_tree()
	var ok = root.screen=="formation"
	for i in 6:
		ok = ok and Rect2(Vector2.ZERO,root.ATLAS.get_size()).encloses(root.region(i))
	if ok: print("BH_ART_OK")
	await capture(root,"formacao")
	click(root,Vector2(1060,650))
	var game = root.game
	root.get_node("Rebite").pressed.emit()
	ok = ok and root.aim==2 and root.has_node("Puxar Pingo") and root.hint().contains("2º toque")
	await capture(root,"guincho")
	ok = ok and root.pending.is_empty() and game.state.charges.A==1
	root.back()
	ok = ok and root.aim==-1 and game.state.charges.A==1
	root.back()
	var before = game.snapshot()
	for i in 150:
		root.advance()
	await tree.create_timer(5.0).timeout
	ok = ok and game.snapshot()==before and before.paused
	root.get_node("Continuar").pressed.emit()
	root.get_node("Pingo").pressed.emit()
	click(root,Vector2(400,350))
	ok = ok and root.aim==0 and root.pending.is_empty()
	root.get_node("Cancelar").pressed.emit()
	ok = ok and root.game==game and game.state.charges.A==1
	root.get_node("Muro").pressed.emit()
	root.confirm({"dir":[1,0]})
	root.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	ok = ok and root.screen=="pause" and root.pending.is_empty() and game.state.charges.A==1
	root.back()
	root.change("pause")
	root.get_node("Reiniciar").pressed.emit()
	root.get_node("Confirmar").pressed.emit()
	ok = ok and root.game!=game and root.view.tick==0
	game = root.game
	for i in 3:
		root.change("play")
		var actor = root.NAMES[i]
		click(root,Vector2(145+274*i,660))
		ok = ok and root.aim==i and root.pending.is_empty() and root.view.charges.A==1
		ok = ok and root.get_node(actor).text.contains(root.ACTIONS[i]) and root.hint().contains("2º toque")
		root.advance()
		ok = ok and root.view.tick==0
		if i==1: await capture(root,"escudo")
		click(root,[Vector2(894,348),Vector2(1000,360),Vector2(357,354)][i])
		ok = ok and root.pending.size()==1
		root.advance()
		ok = ok and root.view.charges.A==0 and root.message.contains("−1 carga") and root.message.contains(actor)
		print("Dois toques ",actor," / ",root.message)
		var frozen = root.game.snapshot()
		root.advance()
		click(root,Vector2(850,650))
		ok = ok and not root.review.is_empty() and root.game.snapshot()==frozen and root.movie==0
		root.movie = 0.46
		await capture(root,"efeito"+str(i))
		click(root,Vector2(1120,650))
		ok = ok and root.review.is_empty()
	root.change("play")
	for i in 40: root.advance()
	root.arm(2)
	ok = ok and not root.has_hook_target()
	await capture(root,"semalvo")
	click(root,Vector2(943,655))
	for i in 500:
		if not root.waiting: break
		root.advance()
	ok = ok and root.has_hook_target() and root.aim==2 and not root.waiting
	print("Alvo em ",root.view.tick," ",root.hook_error("A0"),"/",root.hook_error("A1"))
	await capture(root,"previa_cabo")
	var target = "A0" if root.hook_error("A0")=="" else "A1"
	root.confirm({"unit":target})
	root.advance()
	ok = ok and root.review.get("target")==target
	root.movie=0.45
	await capture(root,"puxando")
	root.finish_review()
	root.change("play")
	for i in 478: root.advance()
	ok = ok and root.view.motor.carrier=="B1"
	for tick in [489,521]:
		for step in range(root.view.tick,tick-1): root.advance()
		click(root,Vector2(908,657))
		ok = ok and root.watching
		root.advance()
		var shot = root.review.get("type","")
		print("Tiro ",root.view.tick," ",shot," ",root.message," ",root.outcome() if shot!="" else "")
		ok = ok and shot==("Hit" if tick==489 else "Block") and root.review.target=="B1"
		var snapshot = root.game.snapshot()
		root.movie=0.37
		await capture(root,"tiro"+str(tick))
		root.movie=1.0
		root.queue_redraw()
		await capture(root,"impacto"+str(tick))
		click(root,Vector2(850,650))
		root.advance()
		ok = ok and root.game.snapshot()==snapshot and root.movie==0
		root.finish_review()
	root.guided=false
	root.change("play")
	root.arm(0)
	root.advance()
	ok = ok and root.view.tick==1
	root.guided=true
	root.change("play")
	game = root.game
	if ok: print("QA13 pausa, alvo e cancelamento OK")
	for i in 11:
		if i==0:
			game.state.tick = 1799
			game.state.motor.carrier = "B2"
			game.state.units.B2.pos = Vector2(710,100)
			root.advance()
			ok = ok and root.cause()=="Rebite rival estava com o motor aos 60 s" and root.view.result.winner=="B"
		else:
			for t in 2100:
				if root.screen=="result": break
				if i%2==1 and t==45:
					root.get_node("Pingo").pressed.emit()
					var p = root.view.units.A0.pos+Vector2(150,0)
					await capture(root,"impulso")
					click(root,root.Field.screen(p))
				if i==2 and t==167:
					root.arm(0)
					var first = root.ai.decide(root.view)
					root.arm(2)
					ok = ok and first!=null and root.ai.decide(root.view)==first and root.pending.is_empty()
					root.cancel()
				if i==1 and t==155: await capture(root,"combate")
				root.advance()
				if not root.review.is_empty(): root.finish_review()
			print("Partida ",i," ",root.view.result," t=",root.view.tick)
			ok = ok and root.view.result.winner==("A" if i%2 else "B")
			ok = ok and root.result_title()==("Você venceu!" if i%2 else "Você perdeu")
			if i==1: await capture(root,"resultado")
			if i==2: await capture(root,"derrota")
		if i==10: break
		root.get_node("Revanche").pressed.emit()
		ok = ok and root.screen=="again"
		root.get_node("Lutar  ▶").pressed.emit()
		var s = root.view
		ok = ok and s.tick==0 and s.effects.is_empty() and s.scores=={"A":0,"B":0} and s.charges=={"A":1,"B":1} and root.get_node("Pingo").pressed.get_connections().size()==1
	for tick in [30,330]:
		root.change("play")
		for t in tick:
			root.advance()
			if tick==330 and t==192: await capture(root,"interceptar")
			if tick==330 and t==302: await capture(root,"queda")
			if tick==30 and t==10: await capture(root,"largada")
		var fast = root.quick_action()
		ok = ok and fast==("Buscar motor" if tick==30 else "Fugir com motor")
		if tick==330:
			ok = ok and root.falls.has("B0") and root.last_turn.contains("soltou") and root.view.motor.carrier=="A0"
		click(root,Vector2(1110,655))
		ok = ok and root.pending.size()==1
		for t in 2100:
			if root.view.result: break
			root.advance()
			if not root.review.is_empty(): root.finish_review()
		print("Atalho ",fast," t=",tick," resultado ",root.view.result)
		ok = ok and root.view.result.winner=="A"
	if ok:
		print("QA14 tempo e dez revanches OK")
		print("BH_FLOW_OK")
	tree.quit(0 if ok else 1)
