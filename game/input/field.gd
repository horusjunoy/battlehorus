extends RefCounted

# Os botões e o campo recebem coordenadas locais após o stretch do viewport.
static func screen(p: Vector2) -> Vector2:
	return Vector2(640,360)+(p-Vector2(500,200))*Vector2(1.24952,1.44)

static func project(at: Vector2, graph, tolerance: float):
	var p = (at-Vector2(640,360))/Vector2(1.24952,1.44)+Vector2(500,200)
	var best := INF
	var point = null
	for y in graph.ys:
		var q := Vector2(clampf(p.x,graph.links.front(),graph.links.back()),y)
		if q.distance_to(p)<best:
			point = q
			best = q.distance_to(p)
	for x in graph.links:
		var q := Vector2(x,clampf(p.y,graph.ys[0],graph.ys[1]))
		if q.distance_to(p)<best:
			point = q
			best = q.distance_to(p)
	return point if best<=tolerance else null
