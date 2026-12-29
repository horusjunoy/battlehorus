extends RefCounted

const Outcome = preload("outcome.gd")
const Graph = preload("graph.gd")
var skills
var graph
var cfg: Dictionary
var ids: Array
var state: Dictionary
var replay: Dictionary
var events := []
var seq := 0
var moved := {}
var goals := {}
var last_holder = null
var trail := []
var roles := {}

func nearest(pool: Array, pos: Vector2):
	var best := INF
	var candidate = null
	for u in pool:
		var d = graph.distance(graph.path(u.pos,pos,u.lane))
		if d<best:
			candidate = u
			best = d
	return candidate

func navigate():
	var holder = state.motor.carrier
	var changed = holder!=last_holder
	if changed:
		trail.clear()
		last_holder = holder
	if holder==null:
		goals.clear()
		roles.clear()
		return
	var h = state.units[holder]
	trail.push_front(h.pos)
	if not changed and (state.tick-1)%cfg.pilot.period!=0 and not events.any(func(e): return e.type=="Respawn"):
		return
	var allies := []
	var enemies := []
	for id in ids:
		var u = state.units[id]
		u.opening = false
		if id==holder or u.hp<=0:
			continue
		if u.team==h.team:
			allies.append(u)
		else:
			enemies.append(u)
	var escort = nearest(allies,h.pos)
	var pursuer = nearest(enemies,h.pos)
	var exit = graph.home(h.pos,h.team,h.lane)
	var node = exit
	if h.pos.y not in graph.ys:
		node = Vector2(h.pos.x,exit.y)
	elif (h.pos.x-cfg.motor[0])*(exit.x-cfg.motor[0])<0:
		node = Vector2(cfg.motor[0],h.pos.y)
	roles = {holder:"return"}
	for u in allies:
		var follows = u==escort or pursuer==null
		roles[u.id] = "escort" if follows else "attack"
		goals[u.id] = graph.walk(trail,cfg.pilot.trail).back() if follows else pursuer.pos
	for u in enemies:
		roles[u.id] = "chase" if u==pursuer else "intercept"
		goals[u.id] = h.pos if u==pursuer else node

func _init(config: Dictionary, plans: Array):
	cfg = config
	graph = Graph.new(cfg.maps.cais)
	skills = preload("skills.gd").new(cfg,graph)
	replay = {"version":cfg.version,"plans":plans.duplicate(true),"commands":[]}
	state = {"tick":0,"phase":"ready","paused":false,"scores":{"A":0,"B":0},
		"charges":{"A":cfg.charge.start,"B":cfg.charge.start},"units":{},"effects":[],
		"motor":{"pos":Vector2(cfg.motor[0],cfg.motor[1]),"carrier":null},"result":null}
	for plan in plans:
		for i in plan.slots.size():
			var slot = plan.slots[i]
			var id = plan.team+str(i)
			state.units[id] = {"id":id,"robot":slot[0],"team":plan.team,"lane":slot[1],
				"pos":spawn(plan.team,slot[1]),"hp":cfg.robots[slot[0]].hp,
				"next_shot":1,"respawn_at":0,"status":"alive","opening":true}
	ids = state.units.keys()
	ids.sort()

func spawn(team: String, lane: int) -> Vector2:
	return Vector2(cfg.bases[int(team=="B")],graph.ys[lane])

func snapshot() -> Dictionary:
	return state.duplicate(true)

func record(kind: String, actor = null, target = null, payload := {}):
	seq += 1
	events.append({"match_id":get_instance_id(),"seq":seq,"tick":state.tick,"type":kind,
		"actor":actor,"target":target,"pos":state.units[actor].pos if actor in state.units else state.motor.pos,"payload":payload})

func step(commands := []) -> Array:
	if state.paused or state.result != null:
		return []
	events = []
	moved.clear()
	state.tick += 1
	if state.phase == "ready":
		state.phase = "normal"
	prepare()
	navigate()
	skills.apply(self,commands)
	for id in ids:
		var u = state.units[id]
		if u.hp <= 0 or id in moved:
			continue
		var loaded = id == state.motor.carrier
		var goal = graph.home(u.pos,u.team,u.lane) if loaded else goals.get(id,state.motor.pos)
		if state.motor.carrier != null or u.pos.x == cfg.motor[0]:
			u.opening = false
		if u.opening:
			goal = Vector2(cfg.motor[0],graph.ys[u.lane])
		var speed: float = cfg.robots[u.robot].speed
		if loaded:
			speed *= cfg.carry_factor
		moved[id] = graph.walk(graph.path(u.pos,goal,u.lane),speed/cfg.hz)
		if loaded and moved[id].size()>2:
			trail.push_front(moved[id][1])
		u.pos = moved[id].back()
	combat()
	collect()
	var reason = Outcome.resolve(state,cfg)
	if reason == "extra":
		state.phase = reason
		record("Extra")
	elif reason != "":
		finish(null if reason=="draw" else state.units[state.motor.carrier].team,reason)
	return events

func prepare():
	state.effects = state.effects.filter(func(e): return e.expires>state.tick)
	if state.tick%cfg.charge.period==0:
		for team in ["A","B"]:
			state.charges[team] = mini(cfg.charge.cap,state.charges[team]+1)
	for id in ids:
		var u = state.units[id]
		if u.respawn_at == state.tick:
			u.hp = cfg.robots[u.robot].hp
			u.pos = spawn(u.team,u.lane)
			u.status = "alive"
			u.respawn_at = 0
			u.next_shot = state.tick
			u.opening = state.motor.carrier == null
			record("Respawn",id)

func combat():
	var damage := {}
	for id in ids:
		var u = state.units[id]
		if u.hp <= 0 or u.next_shot > state.tick:
			continue
		var stats = cfg.robots[u.robot]
		var target = null
		var best := INF
		for other in ids:
			var v = state.units[other]
			if v.team == u.team or v.hp <= 0:
				continue
			var d: float = u.pos.distance_to(v.pos)
			if d <= stats.range and graph.straight(u.pos,v.pos) and (d < best or other == state.motor.carrier):
				target = other
				best = d
				if other == state.motor.carrier:
					break
		if target != null:
			u.next_shot = state.tick+stats.period
			if is_finite(skills.barrier(state,u,state.units[target].pos)):
				record("Block",id,target,{"to":state.units[target].pos})
				continue
			damage[target] = damage.get(target,0)+stats.damage
			record("Hit",id,target,{"damage":stats.damage,"to":state.units[target].pos})
	for id in ids:
		if id not in damage:
			continue
		var u = state.units[id]
		u.hp = maxi(0,u.hp-damage[id])
		if u.hp == 0:
			u.status = "dead"
			u.respawn_at = state.tick+cfg.respawn
			state.effects = state.effects.filter(func(e): return e.owner != id)
			record("Down",id)
			if state.motor.carrier == id:
				state.motor.carrier = null
				state.motor.pos = u.pos
				moved.clear()
				record("Drop",id)

func collect():
	var motor = state.motor
	if motor.carrier != null:
		motor.pos = state.units[motor.carrier].pos
		return
	var contenders := []
	var teams := {}
	var best := INF
	var picked = null
	for id in ids:
		var u = state.units[id]
		if u.hp <= 0 or not graph.contact(moved.get(id,[u.pos]),motor.pos,cfg.pickup_radius):
			continue
		contenders.append(id)
		teams[u.team] = true
		var d: float = graph.distance(graph.path(u.pos,motor.pos))
		if d < best:
			best = d
			picked = id
	if teams.size() > 1:
		for id in contenders:
			var u = state.units[id]
			u.pos = graph.walk(graph.path(u.pos,graph.home(u.pos,u.team,u.lane),u.lane),cfg.push).back()
		record("Clash",null,null,{"units":contenders})
	elif picked != null:
		motor.carrier = picked
		motor.pos = state.units[picked].pos
		record("Pickup",picked)

func finish(team, reason: String):
	state.phase = "ended"
	state.result = {"winner":team,"reason":reason}
	if team != null:
		state.scores[team] = 1
	record("End",state.motor.carrier,null,state.result.duplicate())
