
extends RefCounted

static func resolve(s: Dictionary, c: Dictionary) -> String:
	if s.motor.carrier != null:
		var u = s.units[s.motor.carrier]
		if s.tick > c.normal:
			return "pickup"
		if u.pos.x == c.bases[int(u.team=="B")]:
			return "delivery"
		if s.tick == c.normal:
			return "clock"
	elif s.tick == c.normal:
		return "extra"
	elif s.tick == c.normal+c.extra:
		return "draw"
	return ""
