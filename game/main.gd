extends "res://view/cais.gd"

const Config = preload("sim/config.gd")
const Match = preload("sim/match.gd")
const Rival = preload("ai/rival.gd")
var game
var ai
var pending := []
var checking := false
var press = null

func _ready():
	get_tree().quit_on_go_back = false
	checking = "--check" in OS.get_cmdline_user_args()
	load_game()
	if checking:
		run_check.call_deferred()

func run_check():
	await preload("tests/flow.gd").run(self)

func load_game():
	cfg = Config.load_rules()
	if cfg.is_empty():
		change("error")
		return
	Engine.physics_ticks_per_second = cfg.hz
	ai = Rival.new(cfg)
	change("formation")

func button(title: String, x: int, y: int, width: int, action: Callable, color := GOLD, height := 88, icon_id := -1):
	var b := Button.new()
	b.name = title
	b.text = title if icon_id<0 else title+"\n"+ACTIONS[icon_id]
	b.accessibility_name = b.text
	b.position = Vector2(x,y)
	b.size = Vector2(width,height)
	b.add_theme_font_size_override("font_size",24)
	if icon_id>=0:
		b.add_theme_font_size_override("font_size",22)
		var icon := AtlasTexture.new()
		icon.atlas = ATLAS
		icon.region = region(icon_id)
		b.icon = icon
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width",72)
	for state in ["normal","hover","pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = color if state=="normal" else color.lightened(0.2) if state=="hover" else color.darkened(0.15)
		style.set_corner_radius_all(18)
		style.content_margin_left = 10
		style.content_margin_right = 10
		style.border_width_bottom = 6
		style.border_color = color.darkened(0.38)
		b.add_theme_stylebox_override(state,style)
		b.add_theme_color_override("font_color" if state=="normal" else "font_"+state+"_color",INK)
	b.add_theme_color_override("font_focus_color",INK)
	b.pressed.connect(action)
	add_child(b)
	return b

func toggle_guidance():
	guided = not guided
	controls()

func _process(delta):
	if screen!="play": return
	if not review.is_empty() and movie<1.0:
		movie = minf(1.0,movie+delta/1.35)
		queue_redraw()
	elif aim>=0 and guided:
		preview_time += delta
		queue_redraw()

func replay_action():
	movie = 0.0
	queue_redraw()

func watch_shot():
	if not pending.is_empty(): return
	arm(-1)
	watching = true
	controls()

func finish_review():
	review.clear()
	flashes.clear()
	message = ""
	controls()

func change(next: String, defer_controls := false):
	review.clear()
	watching = false
	waiting = false
	screen = "play" if next=="resume" else next
	aim = -1
	pending.clear()
	press = null
	message = ""
	if next in ["formation","again","play"]:
		game = Match.new(cfg,Config.plans(cfg))
		navigator = game.graph
		preview_skills = game.skills
		view = game.snapshot()
		last_drop = ""
		flashes.clear()
		falls.clear()
		last_turn = ""
		turn_until = 0
	if game:
		game.state.paused = next in ["pause","restart","leave"]
		view = game.snapshot()
	if defer_controls: controls.call_deferred()
	else: controls()

func controls():
	for b in get_children():
		remove_child(b)
		b.queue_free()
	match screen:
		"error": button("Tentar de novo",490,395,300,load_game)
		"formation","again":
			button("Passo a passo" if guided else "Tempo real",707,614,255,toggle_guidance,BLUE if guided else WHITE)
			button("Lutar  ▶",982,614,270,change.bind("play")).grab_focus()
		"play":
			button("Ⅱ  Pausa",1060,10,190,change.bind("pause"),WHITE)
			if not review.is_empty():
				button("Rever tiro" if review.type!="Cast" else "Rever ação",727,615,242,replay_action,WHITE)
				button("Continuar",984,615,272,finish_review)
				queue_redraw()
				return
			if watching:
				button("Cancelar",1004,614,260,cancel,WHITE)
				queue_redraw()
				return
			for i in 3:
				button(NAMES[i],16+274*i,615,260,arm.bind(i),GOLD if aim==i else BLUE,90,i)
			if aim<0:
				button("Ver tiro",836,614,155,watch_shot,WHITE,92)
				var fast = button("Impulso rápido",1004,614,260,quick_dash,GOLD,92)
				fast.add_theme_font_size_override("font_size",21)
				fast.button_down.connect(func(): pressed_action = quick_action())
				update_fast()
			if aim>=0:
				button("Cancelar",1064,615,198,cancel,WHITE)
			if aim==0:
				var dash = button("Avançar na rota",737,314,300,dash_route)
				dash.text = "Pingo → Sua base" if view.motor.carrier=="A0" else ("Pingo → Rival" if view.motor.carrier!=null else "Pingo → Motor")
			if aim==1:
				for i in 4:
					var direction = button(["←","↑","↓","→"][i],216+i*150+int(i>=2)*270,316,140,confirm.bind({"dir":[[-1,0],[0,-1],[0,1],[1,0]][i]}))
					direction.text += "\n"+["Esquerda","Cima","Baixo","Direita"][i]
					direction.add_theme_font_size_override("font_size",22)
			if aim==2:
				for i in 2:
					button("Puxar "+NAMES[i],238+i*566,314,268,confirm.bind({"unit":"A"+str(i)}))
				update_targets()
				if guided and not has_hook_target():
					button("Buscando…" if waiting else "Esperar alvo",834,615,219,wait_for_ally,BLUE)
		"pause":
			button("Continuar",450,265,380,change.bind("resume")).grab_focus()
			button("Reiniciar",450,371,380,change.bind("restart"),WHITE)
			button("Sair da partida",450,477,380,change.bind("leave"),WHITE)
		"restart","leave","quit":
			button("Voltar",328,400,300,back,WHITE)
			button("Confirmar",652,400,300,accept)
		"result":
			button("Formação",300,485,320,change.bind("formation"),WHITE)
			button("Revanche",660,485,320,change.bind("again"))
	queue_redraw()

# O atalho usa apenas a reta atual. O comando passa pela validação normal.
var pressed_action := ""

func quick_dash():
	if pressed_action=="" or pressed_action!=quick_action() or not pending.is_empty():
		return
	pressed_action = ""
	aim = 0
	dash_route()

func update_fast():
	var fast = get_node_or_null("Impulso rápido")
	if not fast: return
	var action = quick_action()
	fast.visible = action!=""
	if fast.visible:
		fast.text = action+"\nPingo  •  usa 1 de %d"%view.charges.A
		fast.accessibility_name = fast.text

func dash_route():
	var p = route_point()
	if p==view.units.A0.pos:
		notice("Pingo já chegou. Escolha outro ponto na linha amarela.")
		return
	confirm({"point":[p.x,p.y]})

func update_targets():
	if screen!="play" or aim!=2:
		return
	for i in 2:
		var b = get_node("Puxar "+NAMES[i])
		var id = "A"+str(i)
		var error = hook_error(id)
		var tip = hook_tip(id) if error=="" else ""
		if b.disabled == (error!="") and b.get_meta("reason","_")==error+tip:
			continue
		b.set_meta("reason",error+tip)
		b.add_theme_font_size_override("font_size",20)
		b.disabled = error!=""
		if b.disabled:
			var style = b.get_theme_stylebox("normal").duplicate()
			style.bg_color = INK
			style.border_color = RED
			style.border_width_bottom = 3
			b.add_theme_stylebox_override("disabled",style)
			b.add_theme_color_override("font_disabled_color",WHITE)
		b.text = "Puxar "+NAMES[i]+"\n"+tip if error=="" else NAMES[i]+"\n"+{"blocked":"Fora da reta","target":"Na oficina","range":"Muito longe","here":"Já está aqui"}.get(error,"Sem carga")
		b.accessibility_name = b.text

func accept():
	match screen:
		"restart": change("play")
		"leave": change("formation")
		"quit": get_tree().quit()

func cancel():
	arm(-1)

func wait_for_ally():
	waiting = true
	message = ""
	controls()

func arm(i: int):
	if not pending.is_empty() and i>=0: return
	watching = false
	waiting = false
	preview_time = 0
	aim = -1
	message = ""
	press = null
	if i>=0:
		var u = view.units["A"+str(i)]
		if u.hp<=0:
			notice("Retorna em %d s"%ceili(float(u.respawn_at-view.tick)/cfg.hz))
		elif view.charges.A<cfg.charge.cost:
			notice("Sem carga. Aguarde %d s para usar um especial."%charge_delay())
		else:
			aim = i
	controls()

func confirm(target: Dictionary):
	if aim<0 or screen!="play" or not pending.is_empty():
		return
	if aim==2 and hook_error(target.unit)=="here":
		notice("Sem gasto. Esse aliado já está ao lado de Rebite.")
		return
	var cmd = game.skills.command(view,"A"+str(aim),target)
	var error = game.skills.preview(view,cmd)
	if error!="":
		notice("Sem gasto • "+reason(error))
		return
	pending.append(cmd)
	cancel()

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		back()
	elif screen=="play" and event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		var at = get_global_transform_with_canvas().affine_inverse()*event.position
		if event.pressed:
			press = at
		elif press!=null and press.distance_to(at)<40:
			press = null
			tap(at)

func tap(at: Vector2):
	if not review.is_empty() or watching: return
	var holder = view.motor.carrier
	if aim in [-1,2] and holder!=null and holder[0]=="B" and holder in icons and icons[holder].distance_to(at)<56:
		watch_shot()
		return
	if aim==2 and Field.screen(view.motor.pos).distance_to(at)<50 and holder==null:
		notice("Rebite só puxa aliados. Toque em Pingo para buscar a caixa.")
		return
	# Os nomes azuis na arena também são atalhos. Em mira, o alvo tem prioridade.
	for id in ["A0","A1","A2"]:
		if id not in icons: continue
		var delta_pos: Vector2 = at-icons[id]
		if abs(delta_pos.x)<=46 and delta_pos.y>=21 and delta_pos.y<=58:
			if aim==2 and id!="A2":
				confirm({"unit":id})
			else:
				arm(int(id[1]))
			return
	if aim<0:
		for id in ["A0","A1","A2"]:
			if icons.has(id) and icons[id].distance_to(at)<=43:
				arm(int(id[1]))
				return
	if aim==0:
		var p = Field.project(at,game.graph,cfg.pickup_radius)
		if p!=null:
			confirm({"point":[p.x,p.y]})
		else:
			notice("Sem gasto. Toque na linha amarela ou no botão amarelo.")
	elif aim==2:
		for id in ["A0","A1"]:
			if icons.has(id) and icons[id].distance_to(at)<=54:
				confirm({"unit":id})
				return
		notice("Sem gasto. Toque em Puxar quando um aliado estiver na mesma reta.")
	elif aim==1:
		notice("Sem gasto. Toque em uma seta para ativar o escudo.")

func back():
	match screen:
		"play":
			if not review.is_empty(): finish_review()
			elif aim>=0 or watching: cancel()
			else: change("pause")
		"pause": change("resume")
		"restart","leave": change("pause")
		"result","quit","again": change("formation")
		"formation": change("quit")
		"error": get_tree().quit()

func _notification(what):
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		back()
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED] and screen=="play":
		change("pause",true)

func _physics_process(_delta):
	if not checking:
		advance()

func advance():
	if screen!="play" or not review.is_empty() or (guided and aim>=0 and not waiting):
		return
	var cmd = ai.decide(view)
	if cmd: pending.append(cmd)
	var prior = view
	var events = game.step(pending)
	pending.clear()
	view = game.snapshot()
	flashes = flashes.filter(func(e): return view.tick-e.tick<flash_life(e))
	if waiting and has_hook_target():
		waiting = false
		message = ""
		controls()
	elif aim==2:
		update_targets()
	elif aim<0:
		update_fast()
	track_turn(events)
	for e in events:
		if e.type in ["Cast","Hit","Block"]:
			if e.type=="Cast":
				e = e.duplicate(true)
				var mover = e.target if e.payload.skill=="hook" else e.actor
				e.payload.visual_from = icons.get(mover,Field.screen(e.payload.from))
			flashes.append(e)
			if watching and e.type in ["Hit","Block"] and e.actor[0]=="A" and not view.result:
				if prior.motor.carrier==null or prior.motor.carrier[0]=="A" or e.target==prior.motor.carrier:
					watching = false
					review = e.duplicate(true)
					review.hp_before = prior.units[e.target].hp
					movie = 0.0
					notice(side_name(e.actor)+" atirou em "+side_name(e.target))
					controls()
		if e.type=="Rejected" and e.actor.begins_with("A"):
			notice(reason(e.payload.reason))
		if e.type=="Drop" and e.actor.begins_with("A"):
			last_drop = "na ponte" if e.pos.y not in game.graph.ys else ("na pista de cima" if e.pos.y==game.graph.ys[0] else "na pista de baixo")
		if e.type=="Cast" and e.actor.begins_with("A"):
			notice(cast_text(e))
			if guided and not view.result:
				flashes = [e]
				review = e.duplicate(true)
				review.before = prior.motor.carrier
				review.previous_pos = prior.motor.pos
				movie = 0.0
				controls()
		if e.type=="Clash" and aim<0 and view.tick>=until:
			notice("Os dois times chegaram juntos. O motor continua livre.")
	if aim>=0 and view.units["A"+str(aim)].hp<=0:
		arm(aim)
	if view.result!=null:
		change("result")
	queue_redraw()
