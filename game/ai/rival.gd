
extends RefCounted

var cfg: Dictionary
var graph
var skills
var team: String

func _init(config: Dictionary, side := "B"):
	cfg = config
	team = side
	graph = preload("../sim/graph.gd").new(cfg.maps.cais)
	skills = preload("../sim/skills.gd").new(cfg,graph)

func remaining(u: Dictionary) -> float:
	return graph.distance(graph.path(u.pos,graph.home(u.pos,team,u.lane),u.lane))

func decide(view: Dictionary):
	if (view.tick+1)%cfg.pilot.decision != 0:
		return null
	var p = view.units[team+"0"]
	var wall = view.units[team+"1"]
	var hook = view.units[team+"2"]
	var carrier = view.units.get(view.motor.carrier)
	var own = carrier != null and carrier.team==team
	if own and remaining(carrier)-remaining(hook)>=cfg.pilot.saving:
		var pull = skills.command(view,hook.id,{"unit":carrier.id})
		if skills.preview(view,pull)=="":
			return pull
	if not carrier or carrier.id==p.id:
		var dest: Vector2 = graph.home(p.pos,team,p.lane) if own else view.motor.pos
		var reach = cfg.robots.pingo.loaded if own else cfg.robots.pingo.dash
		var to: Vector2 = p.pos.move_toward(dest,reach)
		var dash = skills.command(view,p.id,{"point":[to.x,to.y]})
		if skills.preview(view,dash)=="":
			var end = skills.destination(view,p,to)
			if (own and end==dest) or (not own and graph.contact([p.pos,end],dest,cfg.pickup_radius)):
				return dash
	if own and not view.effects.any(func(e): return e.owner==wall.id and e.expires>view.tick+1):
		var ids = view.units.keys()
		ids.sort()
		for id in ids:
			var enemy = view.units[id]
			if enemy.team==team or enemy.hp<=0 or enemy.pos==wall.pos:
				continue
			var distance = enemy.pos.distance_to(carrier.pos)
			if distance>cfg.robots[enemy.robot].range or not graph.straight(enemy.pos,carrier.pos):
				continue
			if not is_equal_approx(distance,enemy.pos.distance_to(wall.pos)+wall.pos.distance_to(carrier.pos)):
				continue
			var dir: Vector2 = wall.pos.direction_to(enemy.pos)
			var shield = skills.command(view,wall.id,{"dir":[roundi(dir.x),roundi(dir.y)]})
			if skills.preview(view,shield)=="":
				return shield
	return null
