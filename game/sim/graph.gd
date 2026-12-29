extends RefCounted

var ys: Array
var links: Array

func _init(map: Dictionary):
	ys = map.lane_y
	links = map.links

func valid(p: Vector2) -> bool:
	return (p.y in ys and p.x >= links.front() and p.x <= links.back()) or (p.x in links and p.y >= ys[0] and p.y <= ys[1])

func straight(a: Vector2, b: Vector2) -> bool:
	return a == b or (a.x == b.x and a.x in links) or (a.y == b.y and a.y in ys)

func home(p: Vector2, team: String, lane: int) -> Vector2:
	var x: float = links.front() if team == "A" else links.back()
	if p.x == x or p.y in ys:
		return Vector2(x,p.y)
	var y: float = ys[lane] if p.y == (ys[0]+ys[1])/2 else ys[int(p.y > (ys[0]+ys[1])/2)]
	return Vector2(x,y)

# Somente trechos verticais precisam escolher uma pista de saída.
func path(a: Vector2, b: Vector2, lane := 0) -> Array:
	if straight(a,b):
		return [a,b]
	var best := INF
	var route := []
	for y in [ys[lane],ys[1-lane]]:
		if a.y != y and a.x not in links:
			continue
		for x in links:
			if b.y != y and b.y not in ys and x != b.x:
				continue
			var pts := [a,Vector2(a.x,y),Vector2(x,y),Vector2(x,b.y),b]
			if b.y not in ys:
				pts = [a,Vector2(a.x,y),Vector2(b.x,y),b]
			var length := distance(pts)
			if length < best:
				best = length
				route = pts
	return route

func distance(points: Array) -> float:
	var total := 0.0
	for i in range(1,points.size()):
		total += points[i-1].distance_to(points[i])
	return total

func walk(points: Array, amount: float) -> Array:
	var passed := [points[0]]
	for i in range(1,points.size()):
		var a: Vector2 = points[i-1]
		var b: Vector2 = points[i]
		if a == b:
			continue
		passed.append(a.move_toward(b,amount))
		amount -= a.distance_to(b)
		if amount <= 0:
			break
	return passed

func contact(points: Array, p: Vector2, radius: float) -> bool:
	for i in points.size():
		var q: Vector2 = points[i]
		if i and q != points[i-1]:
			q = Geometry2D.get_closest_point_to_segment(p,points[i-1],q)
		if q.distance_to(p) <= radius and distance(path(q,p)) <= radius:
			return true
	return false
