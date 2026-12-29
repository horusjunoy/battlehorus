extends SceneTree

const Config = preload("../sim/config.gd")
const Match = preload("../sim/match.gd")
var c := Config.load_rules()
var failed := 0
var total := 0

func fresh():
	return Match.new(c,Config.plans(c))

func check(ok: bool, title: String):
	total += 1
	if not ok:
		failed += 1
	print("PASSOU " if ok else "FALHOU ",title)

func _initialize():
	var a = fresh()
	var b = fresh()
	var s = a.snapshot()
	var alive = s.units.values().filter(func(u): return u.hp>0)
	check(alive.size()==6 and s.motor.pos==Vector2(500,200) and s.motor.carrier==null and s.charges=={"A":1,"B":1},"QA01 início")
	s.units.A0.hp = 0
	var same := true
	for i in 30:
		if a.step()!=b.step():
			same = false
	check(same and a.snapshot()==b.snapshot() and abs(a.state.units.A0.pos.x-158)<0.001,"QA02 movimento e isolamento")
	battle()
	clock_cases()
	powers()
	ai_cases()
	crossings()
	print(total," verificações, ",failed," falhas")
	quit(int(failed>0))

func fixture(points: Dictionary, carrier = null):
	var a = fresh()
	for u in a.state.units.values():
		u.opening = false
		if u.id in points:
			u.pos = points[u.id]
		else:
			u.hp = 0
	a.state.motor.carrier = carrier
	if carrier != null:
		a.state.motor.pos = points[carrier]
	return a

func types(events):
	return events.map(func(e): return e.type)

func battle():
	var a = fixture({"A0":Vector2(350,100),"B0":Vector2(400,100)},"A0")
	var s = a.state
	s.units.A0.hp = 9
	s.units.B0.hp = 9
	var log = types(a.step())
	check(log.count("Down")==2 and "Drop" in log and s.motor.pos==s.units.A0.pos and s.motor.carrier==null,"QA03 duplo nocaute")
	for i in 89:
		a.step()
	check(s.units.A0.hp==0 and types(a.step()).count("Respawn")==2 and s.units.A0.hp==90,"QA03 retorno em 91")
	a = fixture({"A0":Vector2(500,190),"B0":Vector2(500,210)})
	check("Clash" in types(a.step()) and a.state.motor.carrier==null and abs(a.state.units.A0.pos.y-144.6)<0.001 and abs(a.state.units.B0.pos.y-255.4)<0.001,"QA04 recuo")
	a = fixture({"A0":Vector2(500,200),"A1":Vector2(500,200)})
	a.step()
	check(a.state.motor.carrier=="A0","QA04 vaga")
	a = fixture({"A0":Vector2(150,100)},"A0")
	for i in 30:
		a.step()
	check(abs(a.state.units.A0.pos.x-95.4)<0.001,"QA05 velocidade")
	var ends := 0
	for i in 30:
		ends += types(a.step()).count("End")
	check(ends==1 and a.state.scores.A==1,"QA05 entrega única")

func clock_cases():
	for x in [81,300,400]:
		var a = fixture({"A0":Vector2(x,100),"B0":Vector2(460,100)},"A0")
		a.state.tick = 1799
		if x == 400:
			a.state.units.A0.hp = 1
		a.step()
		var expected = {81:"delivery",300:"clock",400:"extra"}[x]
		check((a.state.phase if a.state.result==null else a.state.result.reason)==expected,"QA06 "+expected)
	for mode in [0,1,2,3]:
		var a = fixture({})
		a.state.tick = 1799
		var extra = "Extra" in types(a.step())
		if mode != 0:
			a.state.tick = 2099
		for id in (["A0","B0"] if mode==2 else ([] if mode==3 else ["A0"])):
			a.state.units[id].hp = 90
			a.state.units[id].pos = Vector2(500,200)
		a.step()
		var before = a.snapshot()
		check(extra and before.result.reason==("pickup" if mode<2 else "draw") and a.step().is_empty() and before==a.snapshot(),"QA07 cenário "+str(mode))

func powers():
	var a = fixture({"A1":Vector2(100,100)})
	var s = a.state
	for i in 239:
		a.step()
	var ok = s.charges.A==1
	a.step()
	ok = ok and s.charges.A==2
	for i in 240:
		a.step()
	check(ok and s.charges.A==2,"QA08 reserva")
	for i in 3:
		var cmd = a.skills.command(s,"A1",{"dir":[1,0]})
		var events = a.step([cmd])
		check(events[0].type==("Cast" if i<2 else "Rejected") and s.charges.A==maxi(0,1-i),"QA08 uso "+str(i+1))
	for x in [500,320]:
		a = fixture({"A0":Vector2(500,100),"A2":Vector2(320,300)})
		s = a.state
		s.tick = 240
		s.charges.A = 2
		var cmd = a.skills.command(s,"A0",{"point":[500,200]})
		a.step([cmd])
		s.units.A2.pos = Vector2(x,300)
		cmd = a.skills.command(s,"A2",{"unit":"A0"})
		var preview = a.skills.preview(s,cmd)
		var events = a.step([cmd])
		if x==500:
			check(preview=="" and s.motor.carrier=="A0" and s.motor.pos==Vector2(500,300) and s.units.A2.pos==s.motor.pos and s.charges.A==0,"QA09 combinação")
		else:
			check(preview=="blocked" and events[0].payload.reason==preview and s.charges.A==1,"QA09 esquina")
	a = fixture({"A2":Vector2(500,100)})
	check(a.step([a.skills.command(a.state,"A2",{"unit":"A0"})])[0].type=="Rejected" and a.state.charges.A==1,"QA08 aliado morto")
	a = fixture({"A0":Vector2(300,100)},"A0")
	check(a.step([a.skills.command(a.state,"A0",{"point":[381,100]})])[0].payload.reason=="range","QA10 limite")
	a = fixture({"A0":Vector2(300,100),"B1":Vector2(400,100)})
	s = a.state
	var casts = [a.skills.command(s,"A0",{"point":[450,100]}),a.skills.command(s,"B1",{"dir":[-1,0]})]
	var log = types(a.step(casts))
	check(s.units.A0.pos.x==399 and "Block" in log and s.units.B1.hp==180,"QA10 frente")
	s.units.A0.pos = Vector2(450,100)
	s.units.A0.next_shot = 2
	a.step()
	check(s.units.B1.hp==171,"QA10 costas")
	for i in 73:
		a.step()
	check(s.effects.size()==1 and a.step() is Array and s.effects.is_empty(),"QA10 expiração")

func ai_cases():
	var ai = preload("../ai/rival.gd").new(c)
	var a = fixture({"B0":Vector2(500,100),"B1":Vector2(450,100),"B2":Vector2(560,100),"A0":Vector2(300,100),"A1":Vector2(120,100)},"B0")
	var s = a.state
	s.tick = 11
	var cmd = ai.decide(a.snapshot())
	a.step([cmd])
	check(cmd.skill=="hook" and s.charges.B==0 and s.motor.pos==Vector2(560,100) and a.roles.B0=="return" and a.roles.B1=="escort" and a.roles.A0=="chase" and a.roles.A1=="intercept","QA11 guincho e funções")
	s.motor.carrier = "A0"
	a.step()
	check(a.roles.A0=="return" and a.roles.A1=="escort" and "chase" in a.roles.values(),"QA11 troca")
	a = fresh()
	var b = fresh()
	var same := true
	var count := 0
	while a.state.result==null and a.state.tick<2101:
		cmd = ai.decide(a.snapshot())
		if cmd!=ai.decide(b.snapshot()):
			same = false
		var input = [] if cmd==null else [cmd]
		if a.state.tick==30:
			input.append(a.skills.command(a.state,"A2",{"unit":"B0"}))
		var left = a.step(input)
		var right = b.step(a.replay.commands.slice(count))
		count = a.replay.commands.size()
		for e in left+right:
			e.erase("match_id")
		if left!=right:
			same = false
	print("Sem intervenção válida ",a.state.result," t=",a.state.tick," comandos=",count)
	check(same and count>1 and a.state.result!=null and a.snapshot()==b.snapshot(),"QA12 replay completo")

func crossings():
	var a = fixture({"A0":Vector2(500,120)})
	var s = a.state
	a.step([a.skills.command(s,"A0",{"point":[500,280]})])
	check(s.motor.carrier=="A0" and s.motor.pos.y==280,"QA09 cruzamento sem truncar impulso")
	a = fixture({"A0":Vector2(500,100),"A2":Vector2(500,300)})
	s = a.state
	a.step([a.skills.command(s,"A2",{"unit":"A0"})])
	check(s.motor.carrier=="A0" and s.motor.pos.y==300,"QA09 contato ao longo do cabo")
	a = fixture({"A1":Vector2(200,100)})
	s = a.state
	var cmd = a.skills.command(s,"A1",{"dir":[0,1]})
	var log = a.step([cmd,cmd])
	check(log[0].payload.reason=="busy" and s.effects.size()==1 and a.step([cmd])[0].payload.reason=="stale","QA08 fila e passo")
	var field = preload("../input/field.gd")
	check(field.project(field.screen(Vector2(500,200)),a.graph,c.pickup_radius)==Vector2(500,200) and field.project(field.screen(Vector2(300,200)),a.graph,c.pickup_radius)==null,"QA08 projeção")
