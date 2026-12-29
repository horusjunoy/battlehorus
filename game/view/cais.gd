extends Node2D

const Field = preload("../input/field.gd")
const ARENA = preload("res://arte/arena.png")
const ATLAS = preload("res://arte/ref.png")
const BOX = preload("res://arte/box.png")
const NAMES = ["Pingo","Muro","Rebite","Faísca","Fita","Broca"]
const ACTIONS = ["Dar impulso","Bloquear tiros","Puxar aliado"]
const INK = Color("#0d2034")
const WHITE = Color("#fff6dd")
const BLUE = Color("#61e1eb")
const RED = Color("#ff946a")
const GOLD = Color("#ffda69")
var regions = JSON.parse_string(FileAccess.get_file_as_string("res://data/regioes.json"))
var cfg: Dictionary
var view: Dictionary
var screen := ""
var aim := -1
var flashes := []
var icons := {}
var last_drop := ""
var message := ""
var until := 0
var watching := false
var fallen_icons := {}
var guided := true
var review := {}
var waiting := false
var movie := 0.0
var preview_time := 0.0

func has_hook_target() -> bool:
	return hook_error("A0")=="" or hook_error("A1")==""

func outcome() -> String:
	if review.type=="Block": return "O escudo bloqueou este tiro. Dano zero."
	if review.type=="Hit":
		var hp = view.units[review.target].hp
		var result = "Caiu!" if hp==0 else "Vida restante   %d"%hp
		return "Acertou!   −%d de vida   •   "%mini(review.hp_before,review.payload.damage)+result
	var id = view.motor.carrier
	var mover = review.target if review.payload.skill=="hook" else review.actor
	if review.payload.skill=="dash" and review.payload.from==review.payload.to: return "Pingo ficou no mesmo lugar."
	if view.units[mover].hp<=0: return who(mover)+" caiu logo após a ação."
	if id==mover and review.before!=id: return who(id)+" pegou o motor!"
	if review.payload.skill=="shield":
		return "Ao continuar, o escudo bloqueia tiros desse lado."
	if review.payload.skill=="hook" and id==mover and review.before==id:
		return who(mover)+" trouxe o motor junto até Rebite."
	if review.payload.skill=="hook" and id!=mover:
		return "Rebite ficou no lugar. "+who(mover)+" veio sem o motor."
	var u = view.units[mover]
	var goal = navigator.home(u.pos,"A",u.lane) if id==mover else review.previous_pos
	var after = navigator.distance(navigator.path(review.payload.to,goal))
	var before = navigator.distance(navigator.path(review.payload.from,goal))
	var what = "da base azul." if id==mover else ("do rival." if review.before!=null and review.before[0]=="B" else "do motor.")
	if id!=null and id[0]=="B" and navigator.straight(u.pos,view.motor.pos) and u.pos.distance_to(view.motor.pos)<=cfg.robots[u.robot].range:
		return "Pingo já pode atirar no portador laranja."
	if before==after: return who(mover)+" manteve a distância "+what
	return who(mover)+(" ficou mais perto " if after<before else " ficou mais longe ")+what

func review_panel():
	if review.type!="Cast":
		var a = Vector2(61,658)
		var b = Vector2(241,658)
		portrait(int(review.actor[1]),a,82)
		portrait(int(review.target[1]),b,82,true)
		bolt(a,b,BLUE,movie,review.type=="Block")
		text("Os tiros são automáticos e gratuitos.",300,647,21,WHITE)
		text("Vida zero faz o robô soltar o motor.",300,683,21,GOLD)
		return
	var hook = review.payload.skill=="hook"
	var shield = review.payload.skill=="shield"
	var mover = review.target if hook else review.actor
	var start = Vector2(55,660)
	var dest = Vector2(213,660)
	var t = smoothstep(0.0,1.0,movie)
	if shield:
		for effect in view.effects:
			if effect.owner!=review.actor: continue
			var p = Vector2(123,660)
			portrait(1,p,74)
			var mid = p+effect.dir*44*t
			var side = effect.dir.orthogonal()*36
			draw_line(mid-side,mid+side,BLUE,8,true)
	else:
		var sign_x = 1
		if review.payload.to.x<review.payload.from.x:
			start.x=213
			dest.x=55
			sign_x=-1
		cable(start,dest,GOLD,true)
		if hook: portrait(2,dest,77)
		var p = start.lerp(dest-Vector2(65*sign_x if hook else 0,0),t)
		if review.before==mover: state_pose(mover,false,p,82)
		else: portrait(int(mover[1]),p,76)
	text("Rever é grátis. Continuar retoma a luta.",261,648,21,GOLD)
	text("Cargas disponíveis   %d de %d"%[view.charges.A,cfg.charge.cap],261,685,22,WHITE)

func region(i: int) -> Rect2:
	var r = regions[NAMES[i]]
	return Rect2(r[0],r[1],r[2],r[3])

func notice(text: String):
	message = text
	until = view.tick+int(cfg.hz*2.5)
	queue_redraw()

func reason(code: String) -> String:
	return {"range":"Muito longe. Toque mais perto do robô.","blocked":"Escolha um alvo na mesma reta.","target":"Alvo inválido","empty":"Sem carga","dead":"Robô na oficina"}.get(code,"Tente de novo")

func who(id) -> String:
	return NAMES[int(id[1])]+(" rival" if id[0]=="B" else "")

func text(s: String,x: float,y: float,size:=24,color:=WHITE,width:=-1):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,size,color)

func panel(rect: Rect2, color:=INK, radius:=14):
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	draw_style_box(style,rect)

func portrait(i: int, p: Vector2, size: float, flip:=false, tint:=Color.WHITE):
	var r := region(i)
	var dim := r.size*size/maxf(r.size.x,r.size.y)
	draw_set_transform(p,0,Vector2(-1 if flip else 1,1))
	draw_texture_rect_region(ATLAS,Rect2(-dim/2,dim),r,tint)
	draw_set_transform(Vector2.ZERO)

func ring(p: Vector2, radius: float, color: Color, width:=4.0):
	draw_arc(p,radius,0,TAU,64,color,width,true)

func units():
	icons.clear()
	var ids = view.units.keys()
	ids.sort()
	# Desenhar o portador na coordenada real antes de afastar ícones.
	if not review.is_empty():
		ids.erase(review.actor)
		ids.push_front(review.actor)
	if view.motor.carrier!=null:
		ids.erase(view.motor.carrier)
		ids.push_front(view.motor.carrier)
	for id in ids:
		var u = view.units[id]
		if u.hp<=0: continue
		var actual = Field.screen(u.pos)
		var p = actual
		var side = 1 if u.team=="A" else -1
		var offsets = [0,1,-1,2,-2,3,-3,4,-4,5,-5]
		for offset in offsets:
			p = actual+Vector2(offset*side*96,0)
			if p.x<54 or p.x>1226: continue
			if not icons.values().any(func(q):return abs(q.x-p.x)<92 and abs(q.y-p.y)<105):
				break
		icons[id] = p
		if actual!=p:
			draw_line(actual,p,INK,4)
			draw_circle(actual,6,BLUE if side==1 else RED)
	for e in flashes:
		if e.type!="Cast" or e.payload.skill=="shield": continue
		var hook = e.payload.skill=="hook"
		var mover = e.target if hook else e.actor
		if mover not in icons: continue
		if not review.is_empty() and review.seq!=e.seq: continue
		var t = movie if not review.is_empty() else clampf(float(view.tick-e.tick)/flash_life(e),0,1)
		var start: Vector2 = e.payload.get("visual_from",Field.screen(e.payload.from))
		var dest: Vector2 = icons[mover]
		var end = icons.get(e.actor,Field.screen(e.payload.to)) if hook else dest
		var pulled = start.lerp(dest,smoothstep(0.0,1.0,t))
		if hook:
			var arc = Vector2(0,1 if start.y<360 else -1) if abs(start.x-dest.x)>abs(start.y-dest.y) else Vector2(1 if start.x<640 else -1,0)
			pulled += arc*sin(t*PI)*84
			cable(pulled,end,GOLD,false)
		if not review.is_empty():
			cable(start,dest,GOLD,false)
			portrait(int(mover[1]),start,72,false,Color(1,1,1,0.42))
		icons[mover] = pulled
	draw_falls()
	for id in icons:
		var u = view.units[id]
		var p: Vector2 = icons[id]
		var enemy = u.team=="B"
		var c = RED if enemy else BLUE
		var loaded = id==view.motor.carrier
		draw_circle(p,35,INK)
		if enemy: draw_rect(Rect2(p-Vector2(32,32),Vector2(64,64)),c,false,5)
		else: ring(p,34,c,5)
		if loaded or id=="A"+str(aim):
			ring(p,48,INK,9)
			ring(p,48,GOLD)
		if loaded: ring(p,55,GOLD,3)
		if loaded:
			state_pose(id,false,p-Vector2(0,14),101)
		else:
			portrait(int(id[1]),p-Vector2(0,17),97 if screen!="play" else 84,enemy)
		panel(Rect2(p+Vector2(-45,21),Vector2(90,36)),INK,8)
		text(("■ " if enemy else "● ")+NAMES[int(id[1])],p.x-45,p.y+42,17,c,90)
		var fraction = float(u.hp)/cfg.robots[u.robot].hp
		draw_rect(Rect2(p+Vector2(-38,46),Vector2(76*fraction,6)),c)
		for j in range(1,5):
			draw_rect(Rect2(p+Vector2(-38+j*15.2,46),Vector2(2,6)),INK)
	for e in view.effects:
		var p = icons.get(e.owner,Field.screen(view.units[e.owner].pos))+e.dir*43
		var off = e.dir.orthogonal()*cfg.robots.muro.width*0.5*Vector2(1.24952,1.44)
		draw_line(p-off,p+off,INK,13)
		draw_line(p-off,p+off,BLUE if e.owner[0]=="A" else RED,7)
		draw_circle(p+e.dir*12,7,WHITE)
	for e in flashes:
		if e.type!="Cast" or not review.is_empty() or e.payload.skill=="hook": continue
		var a = Field.screen(e.payload.get("from",e.pos))
		var b = Field.screen(e.payload.to)
		var color = BLUE if e.actor[0]=="A" else RED
		color.a = 1.0-(view.tick-e.tick)/float(flash_life(e))
		draw_line(a,b,color,9 if e.type=="Cast" else 4,true)
		ring(b,12,color)
	var holder = view.motor.carrier
	var box = Field.screen(view.motor.pos)
	var size := 94
	if holder!=null:
		var pos = icons[holder]
		var col = BLUE if holder[0]=="A" else RED
		var tag_y = pos.y+58 if pos.y<450 else pos.y-88
		panel(Rect2(pos.x-54,tag_y,108,31),GOLD,8)
		text("MOTOR",pos.x-54,tag_y+23,19,INK,108)
		if not review.is_empty(): return
		var arrow = icons[holder]+Vector2(-68 if holder[0]=="A" else 68,0)
		draw_circle(arrow,20,INK)
		text("←" if holder[0]=="A" else "→",arrow.x-20,arrow.y+10,31,GOLD,40)
		return
	else:
		draw_circle(box,45,Color(INK,0.7))
		ring(box,45,GOLD)
	draw_texture_rect(BOX,Rect2(box-Vector2.ONE*size/2,Vector2.ONE*size),false)

func flash_life(e: Dictionary) -> int:
	return int(cfg.hz*0.8) if e.type=="Cast" else int(cfg.hz*0.62)

func charge_delay() -> int:
	return ceili(float(cfg.charge.period-view.tick%cfg.charge.period)/cfg.hz)

func shield_duration() -> String:
	return str(float(cfg.robots.muro.shield_ticks)/cfg.hz).replace(".",",")+" s"

func cast_text(e: Dictionary) -> String:
	var action := ""
	match e.payload.skill:
		"dash":
			var length = roundi(e.payload.from.distance_to(e.payload.to))
			action = "Impulso ativado! Pingo avançou na pista" if length else "O escudo rival bloqueou o impulso"
		"shield":
			var face = {Vector2.LEFT:"a esquerda",Vector2.RIGHT:"a direita",Vector2.UP:"cima",Vector2.DOWN:"baixo"}
			for effect in view.effects:
				if effect.owner==e.actor:
					action = "Muro ergueu o escudo para "+face[effect.dir]+" por "+shield_duration()
			if action=="": action = "Muro caiu e o escudo acabou"
		"hook":
			action = "Rebite puxou "+who(e.target)+" até ela"
	return action+"   •   −1 carga"

func hook_error(id: String) -> String:
	if view.units[id].hp>0 and view.units[id].pos==view.units.A2.pos: return "here"
	var cmd = preview_skills.command(view,"A2",{"unit":id})
	return preview_skills.preview(view,cmd)

func route_point() -> Vector2:
	var u = view.units.A0
	var loaded = view.motor.carrier=="A0"
	var dest = navigator.home(u.pos,"A",u.lane) if loaded else view.motor.pos
	var reach = cfg.robots.pingo.loaded if loaded else cfg.robots.pingo.dash
	for next in navigator.path(u.pos,dest,u.lane):
		if next!=u.pos:
			# Não ultrapassar o limite por arredondamento em coordenadas fracionárias.
			return u.pos.move_toward(next,reach-0.001)
	return u.pos

func hint() -> String:
	match aim:
		0: return "2º toque no botão amarelo da pista ou em um ponto da linha amarela."
		1: return  "2º toque em uma seta. Muro bloqueia tiros desse lado por "+shield_duration()+"."
		2:
			if hook_error("A0")!="" and hook_error("A1")!="":
				return "A luta segue até um aliado entrar no alcance." if waiting else "Aliado fora do alcance. Toque em Esperar alvo." if guided else "Espere um aliado entrar na mesma reta."
			return "2º toque em Puxar. O aliado segue as setas até Rebite, com o motor se tiver."
	if view.charges.A==0:
		return "Seus robôs continuam lutando enquanto a carga volta."
	return "Toque no robô para escolher. O atalho amarelo usa 1 carga na hora."

func targeting():
	if aim<0: return
	var u = view.units["A"+str(aim)]
	var p = Field.screen(u.pos)
	if aim==0:
		var reach = cfg.robots.pingo.loaded if view.motor.carrier==u.id else cfg.robots.pingo.dash
		for dir in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
			var q = (u.pos+dir*reach).clamp(Vector2(cfg.bases[0],cfg.maps.cais.lane_y[0]),Vector2(cfg.bases[1],cfg.maps.cais.lane_y[1]))
			if not navigator.straight(u.pos,q) or q==u.pos: continue
			var stop = Field.screen(preview_skills.destination(view,u,q))
			draw_line(p,stop,INK,12)
			draw_line(p,stop,GOLD,6)
			ring(stop,13,GOLD)
		var goal = Field.screen(preview_skills.destination(view,u,route_point()))
		draw_circle(goal,15,GOLD)
		draw_circle(goal,7,INK)
	elif aim==2:
		for id in ["A0","A1"]:
			if not icons.has(id) or hook_error(id)!="": continue
			ring(icons[id],49,GOLD)
			cable(icons[id],icons.A2,GOLD,true)
		ring(icons.A2,44,GOLD)
		var y = icons.A2.y+60 if icons.A2.y<450 else icons.A2.y-90
		panel(Rect2(icons.A2.x-61,y,122,32))
		text("DESTINO",icons.A2.x-61,y+23,18,GOLD,122)

var navigator
var preview_skills

func cause() -> String:
	var id = view.motor.carrier
	match view.result.reason:
		"delivery": return who(id)+" levou o motor à base "+("azul." if id[0]=="A" else "laranja.")
		"clock": return who(id)+" estava com o motor aos %d s"%(cfg.normal/cfg.hz)
		"pickup": return who(id)+" pegou o motor na prorrogação."
	return "Ninguém pegou o motor nos %d s extras."%(cfg.extra/cfg.hz)

func result_title() -> String:
	match view.result.winner:
		"A": return "Você venceu!"
		"B": return "Você perdeu"
	return "Empate"

func overlay():
	draw_rect(Rect2(0,0,1280,720),Color(0.01,0.06,0.13,0.76))
	panel(Rect2(150,76,980,558),Color("#284460"),32)
	panel(Rect2(154,80,972,550),INK,30)
	if screen=="result":
		var win = view.result.winner
		text(result_title(),0,172,60,BLUE if win=="A" else (RED if win=="B" else GOLD),1280)
		panel(Rect2(282,201,716,73),Color("#183955"))
		text("●  VOCÊ  /  AZUL",290,246,23,BLUE,250)
		text("%d  –  %d"%[view.scores.A,view.scores.B],540,251,38,WHITE,200)
		text("RIVAL  /  LARANJA  ■",737,246,22,RED,257)
		text(cause(),0,341,31,WHITE,1280)
		var tip = "Na revanche, toque em Buscar motor nos 3 primeiros segundos."
		if win=="B" and last_drop!="":
			tip = "Perda "+last_drop+". Na revanche, toque em Buscar motor na largada."
		elif win=="A":
			tip = "Seu time ficou com o motor quando o tempo acabou."
			if view.result.reason=="delivery": tip = "A primeira entrega encerra a partida."
			if view.result.reason=="pickup": tip = "Na prorrogação, basta pegar o motor."
		text(tip,0,410,23,GOLD,1280)
	else:
		var title = {"pause":"Pausa","leave":"Sair da partida?","restart":"Reiniciar a partida?","quit":"Sair do jogo?","error":"Falha ao carregar"}[screen]
		text(title,0,205 if screen=="pause" else 310,48,GOLD,1280)

func objective() -> Array:
	var id = view.motor.carrier
	if view.phase=="extra":
		return ["Prorrogação • Motor livre","Quem pegar o motor primeiro vence.",GOLD]
	if id==null:
		if view.motor.pos==Vector2(cfg.motor[0],cfg.motor[1]):
			return ["Busque o motor no centro","Seus robôs correm sozinhos. Use o impulso de Pingo para chegar antes.",GOLD]
		return ["Motor solto! Recupere a caixa dourada","Seus robôs vão até ela automaticamente.",GOLD]
	if id[0]=="A":
		return [who(id)+" está com o motor  ←","Proteja a volta. Seu robô já está indo para a base azul.",BLUE]
	return [who(id)+" pegou o motor  →","Seu time tenta recuperar o motor antes da entrega na base laranja.",RED]

func base_tags():
	for i in 2:
		var x = 15 if i==0 else 1065
		var c = BLUE if i==0 else RED
		panel(Rect2(x,325,200,70),INK)
		text("●  VOCÊ" if i==0 else "■  RIVAL",x,353,20,c,200)
		text("BASE AZUL" if i==0 else "BASE LARANJA",x,381,21,WHITE,200)

func intro():
	text("BATTLE HORUS",32,49,29,GOLD)
	text("Mesmas equipes" if screen=="again" else "ORLA   /   CAIS",34,80,19,BLUE)
	text("Você é do time azul",300,46,32,BLUE)
	text("Pegue o motor no centro e traga-o de volta à sua base para vencer.",300,82,25)
	base_tags()
	for i in 2:
		var y = 328+i*65
		var a = Vector2(227,y)
		var b = Vector2(568,y)
		if i==1:
			a.x = 568
			b.x = 227
		var c = GOLD if i==0 else BLUE
		var dir = 1 if i==0 else -1
		draw_line(a,b,INK,10)
		draw_line(a,b,c,5)
		draw_colored_polygon(PackedVector2Array([b+Vector2(10*dir,0),b+Vector2(-16*dir,-15),b+Vector2(-16*dir,15)]),INK)
		panel(Rect2(276,y-22,245,44),INK)
		text("1   Buscar o motor" if i==0 else "2   Voltar com ele",276,y+8,21,c,245)
	panel(Rect2(559,282,162,36),INK)
	text("MOTOR",559,308,21,GOLD,162)
	panel(Rect2(198,110,884,41),INK)
	text("Os robôs andam e atiram sozinhos. Se o tempo zerar, vence quem tiver o motor.",198,138,20,WHITE,884)
	text("Toque no robô e depois escolha a ação.",34,642,25,GOLD)
	text("A luta pausa enquanto você escolhe e revê a ação." if guided else "Em tempo real, a luta continua durante a escolha.",34,683,21,WHITE)

func _draw():
	draw_texture_rect(ARENA,Rect2(0,0,1280,720),false)
	if screen not in ["play","formation","again"]:
		overlay()
		return
	draw_rect(Rect2(0,0,1280,106),INK)
	draw_rect(Rect2(0,600,1280,120),INK)
	if screen!="play":
		units()
		intro()
		return
	if not review.is_empty():
		text(message,30,46,24,GOLD)
		text(outcome(),30,84,23,WHITE)
	elif watching:
		text("Acompanhando o ataque azul",30,46,30,BLUE)
		var h = view.motor.carrier
		text("Alvo   •   "+side_name(h)+" com o motor" if h!=null and h[0]=="B" else "Aguardando um adversário entrar no alcance.",30,84,22,WHITE)
	elif guided and aim>=0:
		text(("Aguardando aliado" if waiting else "Jogo parado")+"  •  "+NAMES[aim],30,45,30,BLUE)
		text(combat_tip(),30,83,21,WHITE)
	else: tactics_header()
	var left = ceili(float(cfg.normal+(cfg.extra if view.phase=="extra" else 0)-view.tick)/cfg.hz)
	text("%02d:%02d"%[left/60,left%60],756,52,36,GOLD,276)
	text("Você  %d"%view.scores.A,766,85,21,BLUE,120)
	text("%d  Rival"%view.scores.B,892,85,21,RED,120)
	if review.is_empty(): route_marks()
	if aim!=2 and not flashes.any(func(e): return e.type=="Cast" and e.payload.skill=="hook"):
		base_tags()
	units()
	shots()
	targeting()
	var active = message!="" and view.tick<until
	var info = tactical_info()
	if watching: info = "A partida vai pausar no próximo tiro contra o alvo."
	if not review.is_empty():
		var holder = view.motor.carrier
		var status = "Motor livre" if holder==null else side_name(holder)+" está com o motor"
		info = "Jogo parado   •   "+(last_turn.strip_edges() if view.tick<turn_until else status)
	panel(Rect2(148,109,984,44),Color(INK,0.97))
	text(info,148,139,22,GOLD if active or aim>=0 or view.tick<turn_until else WHITE,984)
	if not review.is_empty():
		review_panel()
		return
	if watching:
		text("Os robôs miram e atiram sozinhos.",37,650,27,BLUE)
		text("Eles precisam estar perto e na mesma reta do alvo.",37,686,22,WHITE)
		return
	var diamonds = "◆".repeat(view.charges.A)+"◇".repeat(cfg.charge.cap-view.charges.A)
	if aim==2:
		if guided and not has_hook_target(): return
		var preview_id = 1 if hook_error("A0")!="" and hook_error("A1")=="" else 0
		var dest = Vector2(1027,643)
		var start = Vector2(858,643)
		var progress = clampf(fmod(preview_time if guided else float(view.tick)/cfg.hz,2.0)-0.35,0,1)
		cable(start,dest,GOLD,true)
		portrait(preview_id,start.lerp(dest-Vector2(52,0),progress),57)
		portrait(2,dest,60)
		text("Aliado → Rebite",831,698,19,WHITE,230)
	elif aim>=0:
		text(NAMES[aim]+" selecionado",836,646,20,GOLD,225)
		text("Nenhuma carga gasta",836,679,18,WHITE,225)
	else:
		if quick_action()!="": return
		text(diamonds+"  %d/%d cargas"%[view.charges.A,cfg.charge.cap],998,649,20,GOLD,272)
		text("Próxima carga em %d s"%charge_delay() if view.charges.A<cfg.charge.cap else "Reserva cheia",998,682,18,WHITE,272)

const STATES = preload("res://arte/estados.png")
var falls := {}
var last_turn := ""
var turn_until := 0

func state_pose(id: String, down: bool, p: Vector2, size: float):
	var r = Rect2(512*int(id[1]),0 if down else 512,512,512)
	var face_left = id[0]=="B" if down else id[0]=="A"
	draw_set_transform(p,0,Vector2(-1 if face_left else 1,1))
	draw_texture_rect_region(STATES,Rect2(-Vector2.ONE*size/2,Vector2.ONE*size),r)
	draw_set_transform(Vector2.ZERO)

func side_name(id: String) -> String:
	return NAMES[int(id[1])]+(" azul" if id[0]=="A" else " rival")

func track_turn(events: Array):
	var report := ""
	var taken := ""
	for e in events:
		match e.type:
			"Down":
				falls[e.actor] = e.pos
				if report=="": report = side_name(e.actor)+" caiu!"
			"Drop":
				report = side_name(e.actor)+" caiu e soltou o motor!"
			"Respawn":
				falls.erase(e.actor)
			"Pickup":
				taken = side_name(e.actor)+" pegou o motor!"
	if report!="" or taken!="":
		last_turn = report+("  "+taken if taken!="" else "")
		turn_until = view.tick+int(2.4*cfg.hz)

func draw_falls():
	fallen_icons.clear()
	var occupied = icons.values()
	for id in falls:
		var u = view.units[id]
		if u.hp>0: continue
		var origin = Field.screen(falls[id])
		var p: Vector2 = origin
		# Se outro robô tomou a posição no mesmo passo, manter o caído ao lado.
		for off in [0,1,-1,2,-2,3,-3,4,-4,5,-5]:
			p = origin+Vector2(102*off,0)
			if p.x<60 or p.x>1220: continue
			if not occupied.any(func(q): return abs(p.x-q.x)<100 and abs(p.y-q.y)<110):
				break
		occupied.append(p)
		fallen_icons[id] = p
		var col = RED if id[0]=="B" else BLUE
		var remaining = ceili(float(u.respawn_at-view.tick)/cfg.hz)
		draw_circle(p,39,Color(INK,0.85))
		state_pose(id,true,p-Vector2(0,16),104)
		panel(Rect2(p.x-52,p.y+19,104,38),INK,9)
		text(NAMES[int(id[1])]+"  ×",p.x-52,p.y+35,15,col,104)
		text("Volta em %d s"%remaining,p.x-52,p.y+52,14,WHITE,104)

func hook_tip(id: String) -> String:
	var v = view.units[id]
	var r = view.units.A2
	if id==view.motor.carrier:
		var a = navigator.distance(navigator.path(v.pos,navigator.home(v.pos,"A",v.lane)))
		var b = navigator.distance(navigator.path(r.pos,navigator.home(r.pos,"A",v.lane)))
		if b>a: return "Afasta da base!"
		if b<a: return "Aproxima da base"
		return "Traz o motor junto"
	return "Até Rebite"

func cable(a: Vector2,b: Vector2, col: Color, preview: bool):
	var length = a.distance_to(b)
	if length<8: return
	var dir = a.direction_to(b)
	if preview and length>106:
		a += dir*49
		b -= dir*44
		length = a.distance_to(b)
	var n = dir.orthogonal()
	draw_line(a,b,INK,10,true)
	draw_line(a,b,col,4,true)
	var phase = fmod(preview_time,1.0) if guided and aim>=0 else float(view.tick%cfg.hz)/cfg.hz
	for i in range(1+int(length/42)):
		var distance = (i+phase)*42
		if distance<14 or distance>length-10: continue
		var p = a+dir*distance
		draw_polyline(PackedVector2Array([p-dir*9+n*8,p,p-dir*9-n*8]),INK,10,true)
		draw_polyline(PackedVector2Array([p-dir*9+n*8,p,p-dir*9-n*8]),col,5,true)
	if not preview: ring(a,19,col)

func route_marks():
	var id = view.motor.carrier
	if id==null: return
	var h = view.units[id]
	var home = navigator.home(h.pos,h.team,h.lane)
	var path = navigator.path(h.pos,home,h.lane)
	var col = BLUE if h.team=="A" else RED
	for i in range(1,path.size()):
		var a = Field.screen(path[i-1])
		var b = Field.screen(path[i])
		if a==b: continue
		var dir = a.direction_to(b)
		var n = dir.orthogonal()
		draw_line(a,b,Color(INK,0.76),15,true)
		draw_line(a,b,col,4,true)
		for j in range(1,1+int(a.distance_to(b)/60)):
			var p = a+60*j*dir
			draw_polyline(PackedVector2Array([p-dir*11+n*9,p,p-dir*11-n*9]),col,6,true)

func quick_action() -> String:
	if view.charges.A<cfg.charge.cost or view.units.A0.hp<=0: return ""
	var id = view.motor.carrier
	if id!=null and id[0]=="A" and id!="A0": return ""
	var p = view.units.A0
	var goal = route_point()
	if goal==p.pos or preview_skills.destination(view,p,goal)==p.pos: return ""
	if id=="A0": return "Fugir com motor"
	if id!=null:
		if navigator.straight(p.pos,view.motor.pos) and p.pos.distance_to(view.motor.pos)<=cfg.robots.pingo.range: return ""
		return "Interceptar"
	return "Buscar motor"

func combat_tip() -> String:
	var id = view.motor.carrier
	if aim==2: return "Rebite puxa um aliado azul. A caixa só vem se estiver com ele."
	if aim==1: return "O escudo protege contra tiros. Ele não prende o rival."
	if aim==0: return "O impulso move Pingo em linha reta até o ponto escolhido."
	var fast = quick_action()
	if id==null:
		if fast!="": return "Toque em Buscar motor para dar um impulso com Pingo."
		return "Ao chegar perto da caixa, o robô pega o motor sozinho."
	if id[0]=="B":
		for u in view.units.values():
			if u.team!="A" or u.hp<=0: continue
			if navigator.straight(u.pos,view.motor.pos) and u.pos.distance_to(view.motor.pos)<=cfg.robots[u.robot].range:
				if is_finite(preview_skills.barrier(view,u,view.motor.pos)):
					return "O escudo bloqueia os tiros de "+who(u.id)+"."
				return who(u.id)+" está no alcance e atira sozinho."
		if fast!="": return "Use Interceptar. Pingo se aproxima e atira ao entrar no alcance."
		return "Seu time persegue o rival. Os tiros começam na mesma reta."
	if fast!="": return "Toque em Fugir com motor para acelerar a volta de Pingo."
	if id!="A2" and hook_error(id)=="" and hook_tip(id)=="Aproxima da base":
		return "Rebite → Puxar "+who(id)+" encurta a volta com o motor."
	if view.charges.A>0 and view.units.A1.hp>0:
		return "Muro → seta do lado dos tiros para bloquear ataques."
	return "Proteja a volta. Seu robô já está indo para a base azul."

func tactics_header():
	var id = view.motor.carrier
	if id==null:
		var obj = objective()
		text(obj[0],30,45,31,obj[2])
		text(obj[1] if view.phase=="extra" else combat_tip(),30,82,21,WHITE)
		return
	var h = view.units[id]
	var own = h.team=="A"
	var col = BLUE if own else RED
	var hp = h.hp
	var max_hp = cfg.robots[h.robot].hp
	state_pose(id,false,Vector2(60,51),98)
	text(("VOCÊ" if own else "RIVAL")+"  •  "+NAMES[int(id[1])]+" com o motor",117,40,28,col)
	text(combat_tip(),117,82,19,WHITE)
	panel(Rect2(610,12,143,39),col)
	text("Vida %d/%d"%[hp,max_hp],610,39,18,INK,143)

func tactical_info() -> String:
	if message!="" and view.tick<until: return message
	if aim>=0: return hint()
	if view.tick<turn_until: return last_turn.strip_edges()
	var id = view.motor.carrier
	if id!=null and id[0]=="B":
		return "Vida zero solta a caixa. Toque no rival com o motor para ver o tiro."
	if id!=null:
		return "Siga as setas azuis. Se o portador cair, os dois times podem pegar o motor."
	return hint()

func bolt(a: Vector2, b: Vector2, col: Color, t: float, blocked: bool):
	var dir = a.direction_to(b)
	if dir==Vector2.ZERO: dir = Vector2.RIGHT
	var end = b-dir*43
	var start = a+dir*32
	if blocked: end = start.lerp(end,0.68)
	var flight = clampf(t/0.69,0,1)
	var p = start.lerp(end,flight)
	var tail = start.lerp(p,0.45)
	draw_line(tail,p,INK,15,true)
	draw_line(tail,p,col,9,true)
	draw_circle(p,13,INK)
	draw_circle(p,10,col)
	draw_circle(p,6,Color.WHITE)
	if blocked:
		var n = dir.orthogonal()*32
		draw_line(end-n,end+n,INK,13,true)
		draw_line(end-n,end+n,GOLD,7,true)
	if flight>=1:
		for i in 8:
			var ray = Vector2.RIGHT.rotated(i*TAU/8)
			draw_line(end+ray*12,end+ray*(20+t*9),INK,8,true)
			draw_line(end+ray*12,end+ray*(20+t*9),GOLD if blocked else WHITE,4,true)

func shots():
	var slow = not review.is_empty()
	var shown := {}
	for e in ([review] if slow else flashes):
		if e.type not in ["Hit","Block"]: continue
		var t = movie if slow else float(view.tick-e.tick)/flash_life(e)
		var a: Vector2 = icons.get(e.actor,fallen_icons.get(e.actor,Field.screen(e.pos)))
		var b: Vector2 = icons.get(e.target,fallen_icons.get(e.target,Field.screen(e.payload.to)))
		var c = BLUE if e.actor[0]=="A" else RED
		var blocked = e.type=="Block"
		# Arco visual acima dos retratos quando os dois robôs estão lado a lado.
		if abs(a.y-b.y)<65:
			var dy = 1 if a.y<360 else -1
			var lift = sin(PI*clampf(t/0.69,0,1))*49*dy
			a.y+=lift
			b.y+=lift
		if slow:
			ring(icons.get(e.actor,a),43,BLUE)
			ring(icons.get(e.target,fallen_icons.get(e.target,b)),46,GOLD)
		bolt(a,b,c,t,blocked)
		if t<0.66 or e.target in shown: continue
		shown[e.target]=true
		var label = "BLOQUEOU" if blocked else "−%d"%e.payload.damage
		var width = 132 if blocked else 64
		var x = clampf(b.x-width*0.5,6,1274-width)
		var y = clampf(b.y+(96 if b.y<360 else -129),156,558)
		panel(Rect2(x,y,width,36),INK,9)
		text(label,x,y+26,20 if blocked else 24,GOLD if blocked else c,width)
