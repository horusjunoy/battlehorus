extends RefCounted

static func load_rules() -> Dictionary:
	var c = JSON.parse_string(FileAccess.get_file_as_string("res://data/regras.json"))
	if not c is Dictionary or c.get("version") != 1:
		return {}
	for k in ["maps","charge","robots","lanes","pilot"]:
		if not c.get(k) is Dictionary:
			return {}
	if not c.maps.get("cais") is Dictionary or c.get("start") != ["pingo","muro","rebite"]:
		return {}
	var map = c.maps.cais
	for pair in [[c,"bases",2],[c,"motor",2],[map,"links",3],[map,"lane_y",2],[c.lanes,"A",3],[c.lanes,"B",3]]:
		var arr = pair[0].get(pair[1])
		if not arr is Array or arr.size() != pair[2]:
			return {}
		for n in arr:
			if typeof(n) not in [TYPE_FLOAT,TYPE_INT] or n < 0 or n != floor(n):
				return {}
	for lane in c.lanes.A + c.lanes.B:
		if lane > 1:
			return {}
	if map.links != [c.bases[0],c.motor[0],c.bases[1]] or not (c.bases[0]<c.motor[0] and c.motor[0]<c.bases[1] and map.lane_y[0]<c.motor[1] and c.motor[1]<map.lane_y[1]):
		return {}
	var groups = [[c,"hz normal extra respawn pickup_radius push"],[c.charge,"start cap period cost"],[c.pilot,"period decision trail saving"]]
	for id in c.start:
		if not c.robots.get(id) is Dictionary:
			return {}
		groups.append([c.robots[id],"hp speed damage range period "+{"pingo":"dash loaded","muro":"width shield_ticks","rebite":"hook"}[id]])
	for pair in groups:
		for key in pair[1].split(" "):
			var v = pair[0].get(key)
			if typeof(v) not in [TYPE_FLOAT,TYPE_INT] or v <= 0 or v != floor(v):
				return {}
			pair[0][key] = int(v)
	if not c.get("carry_factor") is float or c.carry_factor <= 0 or c.carry_factor > 1 or c.charge.start > c.charge.cap or c.charge.cost > c.charge.cap:
		return {}
	return c

static func plans(c: Dictionary) -> Array:
	var result := []
	for team in ["A","B"]:
		var slots := []
		for i in c.start.size():
			slots.append([c.start[i],int(c.lanes[team][i])])
		result.append({"team":team,"slots":slots})
	return result
