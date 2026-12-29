
extends RefCounted
const NAMES = {"pingo":"dash","muro":"shield","rebite":"hook"}
var cfg: Dictionary
var graph

func _init(c: Dictionary, g):
	cfg = c
	graph = g

func command(s: Dictionary, id: String, target: Dictionary) -> Dictionary:
	var u = s.units[id]
	return {"tick":s.tick+1,"team":u.team,"actor":id,"skill":NAMES[u.robot],"target":target}

func valid_pair(pair) -> bool:
	if not pair is Array or pair.size()!=2:
		return false
	for n in pair:
		if typeof(n) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(n):
			return false
	return true

func preview(s: Dictionary, cmd: Dictionary, executing := false) -> String:
	if cmd.get("tick") != s.tick+int(not executing):
		return "stale"
	var u = s.units.get(cmd.get("actor"))
	var t = cmd.get("target")
	if not u or cmd.get("team") != u.team or NAMES[u.robot] != cmd.get("skill") or not t is Dictionary:
		return "target"
	if u.hp<=0:
		return "dead"
	if u.status=="stunned":
		return "stunned"
	if s.charges[u.team]<cfg.charge.cost and (executing or cmd.tick%cfg.charge.period!=0):
		return "empty"
	var stats = cfg.robots[u.robot]
	match cmd.skill:
		"dash":
			if not valid_pair(t.get("point")):
				return "target"
			var p := Vector2(t.point[0],t.point[1])
			if p==u.pos or not graph.valid(p):
				return "target"
			if not graph.straight(u.pos,p):
				return "blocked"
			if p.distance_to(u.pos) > (stats.loaded if s.motor.carrier==u.id else stats.dash):
				return "range"
		"shield":
			if not valid_pair(t.get("dir")) or t.dir not in [[1,0],[-1,0],[0,1],[0,-1]]:
				return "target"
		"hook":
			var v = s.units.get(t.get("unit"))
			if not v or v.team!=u.team or v==u or v.hp<=0:
				return "target"
			if not graph.straight(u.pos,v.pos):
				return "blocked"
			if u.pos.distance_to(v.pos)>stats.hook:
				return "range"
	return ""

func barrier(s: Dictionary, u: Dictionary, to: Vector2) -> float:
	var first := INF
	for e in s.effects:
		var owner = s.units[e.owner]
		if owner.team == u.team or e.expires <= s.tick:
			continue
		var normal: Vector2 = e.dir
		var d := normal.dot(u.pos-owner.pos)
		if d>0 and normal.dot(to-owner.pos)<=0:
			var at: Vector2 = u.pos.move_toward(to,d)
			if at.distance_to(owner.pos)<=cfg.robots.muro.width*0.5:
				first = minf(d,first)
	return first

func destination(s: Dictionary, u: Dictionary, to: Vector2) -> Vector2:
	var d := barrier(s,u,to)
	return to if is_inf(d) else u.pos.move_toward(to,maxf(0,d-1))

func apply(game, commands: Array):
	var s = game.state
	var seen := {}
	var valid := []
	for cmd in commands:
		game.replay.commands.append(cmd.duplicate(true))
		var team = cmd.get("team")
		var error := "busy" if team in seen else preview(s,cmd,true)
		seen[team] = true
		if error != "":
			game.record("Rejected",cmd.get("actor"),null,{"reason":error})
		else:
			valid.append(cmd)
	for kind in ["shield","hook","dash"]:
		for cmd in valid:
			if cmd.skill!=kind:
				continue
			var u = s.units[cmd.actor]
			var t = cmd.target
			s.charges[u.team] -= cfg.charge.cost
			var payload := {"skill":kind,"from":u.pos,"to":u.pos}
			match kind:
				"shield":
					s.effects = s.effects.filter(func(e): return e.owner!=u.id)
					s.effects.append({"owner":u.id,"dir":Vector2(t.dir[0],t.dir[1]),"expires":s.tick+cfg.robots.muro.shield_ticks})
				"hook":
					var v = s.units[t.unit]
					payload.from = v.pos
					game.moved[u.id] = [u.pos]
					game.moved[v.id] = [v.pos,u.pos]
					v.pos = u.pos
					v.opening = false
				"dash":
					payload.to = destination(s,u,Vector2(t.point[0],t.point[1]))
					game.moved[u.id] = [u.pos,payload.to]
					u.pos = payload.to
					if u.pos.x==cfg.motor[0] or u.pos.y!=graph.ys[u.lane] or (u.pos.x-cfg.motor[0])*(game.spawn(u.team,u.lane).x-cfg.motor[0])<0:
						u.opening = false
			game.record("Cast",u.id,t.get("unit"),payload)
