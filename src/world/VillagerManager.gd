class_name VillagerManager
extends Node2D
## Manages living villagers & animals with genuine BFS graph pathfinding along
## connected stone roads (including bridges) and brooks, tap-to-greet speech
## bubbles with cooldown gifts, and viewport-following seasonal particles.

signal resident_interacted(resident_id: String, world_pos: Vector2, gift_type: String, gift_amt: int, quote: String)

const GIFT_COOLDOWN_SEC := 20.0
const TAP_RADIUS := 48.0
const BUBBLE_DURATION := 3.6

const SEASON_PARTICLE_COLORS := {
	"spring": Color(1.0, 0.84, 0.90, 0.72),
	"summer": Color(0.68, 0.92, 0.64, 0.66),
	"autumn": Color(0.95, 0.56, 0.24, 0.76),
	"winter": Color(0.96, 0.98, 1.0, 0.82),
}

var _state: VillageState
var _actors: Dictionary = {} # resident_id -> Dict
var _particles: Array[Dictionary] = []
var _is_night: bool = false
var _season_id: String = "spring"
var _view_rect: Rect2 = Rect2(-520, -620, 1040, 1240)
var _tex_glow: Texture2D
var _bubble_data: Dictionary = {} # {"rid", "text", "life", "max_life"}


func _ready() -> void:
	if ResourceLoader.exists("res://assets/art/ui/glow_soft.png"):
		_tex_glow = load("res://assets/art/ui/glow_soft.png")
	_init_ambient_particles()


func _init_ambient_particles() -> void:
	_particles.clear()
	for _i in range(28):
		_particles.append({
			"pos": _random_point_in_rect(_view_rect),
			"vel": Vector2(randf_range(12, 26), randf_range(14, 30)),
			"phase": randf() * TAU,
			"size": randf_range(2.6, 4.8),
		})


func _random_point_in_rect(rect: Rect2) -> Vector2:
	return Vector2(
		randf_range(rect.position.x, rect.end.x),
		randf_range(rect.position.y, rect.end.y)
	)


func set_view_rect(rect: Rect2) -> void:
	if rect.size.x < 10.0 or rect.size.y < 10.0:
		return
	var pad_x := rect.size.x * 0.22
	var pad_y := rect.size.y * 0.22
	_view_rect = Rect2(rect.position - Vector2(pad_x, pad_y), rect.size + Vector2(pad_x * 2.0, pad_y * 2.0))


func set_season(season_id: String) -> void:
	_season_id = season_id if SEASON_PARTICLE_COLORS.has(season_id) else "spring"
	queue_redraw()


func sync_with_state(state: VillageState, mood_id: String) -> void:
	_state = state
	_is_night = (mood_id == "night")
	if _state != null and _state.board != null:
		for rid in _state.unlocked_residents:
			if not _actors.has(rid):
				_spawn_actor(rid)
		# Remove actors if undo rolled back a resident unlock
		var existing := _actors.keys()
		for rid in existing:
			if not _state.unlocked_residents.has(rid):
				var n: Node2D = _actors[rid]["node"]
				if is_instance_valid(n):
					n.queue_free()
				_actors.erase(rid)


func clear_all() -> void:
	for k in _actors.keys():
		var n: Node2D = _actors[k]["node"]
		if is_instance_valid(n):
			n.queue_free()
	_actors.clear()
	_bubble_data.clear()


func _spawn_actor(rid: String) -> void:
	var rdef := GameData.get_resident(rid)
	if rdef.is_empty():
		return
	var holder := Node2D.new()
	holder.z_index = 40

	var sp := Sprite2D.new()
	var sp_path := String(rdef.get("sprite", ""))
	if ResourceLoader.exists(sp_path):
		sp.texture = load(sp_path)
	var base_scale := 0.34 if rid in ["res_cat_orange", "res_snowfox", "res_egret"] else 0.38
	sp.scale = Vector2.ONE * base_scale
	sp.position = Vector2(0, -18)
	holder.add_child(sp)

	var spawn_coord := _pick_home_coord(rdef.get("home_types", []))
	var spawn_pos := HexMath.axial_to_pixel(spawn_coord.x, spawn_coord.y) + Vector2(randf_range(-16, 16), randf_range(-12, 12))
	holder.position = spawn_pos
	add_child(holder)

	holder.scale = Vector2(0.2, 0.2)
	var tw := holder.create_tween()
	tw.tween_property(holder, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var kind := "walker"
	if rid == "res_cat_orange":
		kind = "napper"
	elif rid == "res_egret":
		kind = "glider"
	elif rid == "res_snowfox":
		kind = "roamer"

	_actors[rid] = {
		"node": holder,
		"sprite": sp,
		"base_scale": base_scale,
		"coord": spawn_coord,
		"pos": spawn_pos,
		"path_queue": [] as Array[Vector2],
		"speed": 46.0 if kind == "walker" else (60.0 if kind == "glider" else 34.0),
		"wait": randf_range(0.4, 1.8),
		"kind": kind,
		"bob_t": randf() * TAU,
		"gift_cd": 0.0,
		"home_types": rdef.get("home_types", []),
	}


static func build_adjacency(edges: Array) -> Dictionary:
	var adj: Dictionary = {}
	for e in edges:
		var a: Vector2i = e[0]
		var b: Vector2i = e[1]
		if not adj.has(a):
			adj[a] = []
		if not adj.has(b):
			adj[b] = []
		if not (adj[a] as Array).has(b):
			(adj[a] as Array).append(b)
		if not (adj[b] as Array).has(a):
			(adj[b] as Array).append(a)
	return adj


static func find_graph_path(edges: Array, start: Vector2i, goal: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if start == goal:
		return out
	var adj := build_adjacency(edges)
	if not adj.has(start) or not adj.has(goal):
		return out

	var queue: Array[Vector2i] = [start]
	var came_from: Dictionary = {start: start}
	var found := false
	while not queue.is_empty():
		var cur: Vector2i = queue.pop_front()
		if cur == goal:
			found = true
			break
		for nb in adj.get(cur, []):
			if not came_from.has(nb):
				came_from[nb] = cur
				queue.append(nb)
	if not found:
		return out

	var rev: Array[Vector2i] = []
	var step := goal
	while step != start:
		rev.append(step)
		step = came_from[step]
	rev.reverse()
	return rev


func _pick_home_coord(home_types: Array) -> Vector2i:
	if _state == null or _state.board.is_empty():
		return Vector2i.ZERO
	var preferred: Array[Vector2i] = []
	var fallback: Array[Vector2i] = []
	for k in _state.board.keys():
		var e: Dictionary = _state.board[k]
		var c := Vector2i(int(e["q"]), int(e["r"]))
		fallback.append(c)
		if home_types.has(String(e["id"])):
			preferred.append(c)
	var pool := preferred if not preferred.is_empty() else fallback
	return pool[randi() % pool.size()]


func _plan_next_path(act: Dictionary) -> void:
	if _state == null or _state.board.is_empty():
		return
	var kind := String(act["kind"])
	var cur_coord: Vector2i = act["coord"]
	var queue: Array[Vector2] = []
	var edges: Array = []
	if kind == "walker":
		edges = _state.road_edges
	elif kind == "glider":
		edges = _state.water_edges

	if not edges.is_empty():
		var adj := build_adjacency(edges)
		var nodes := adj.keys()
		if not nodes.is_empty():
			# If currently not on the network, step onto the nearest network tile first
			if not adj.has(cur_coord):
				var entry_c: Vector2i = nodes[randi() % nodes.size()]
				queue.append(HexMath.axial_to_pixel(entry_c.x, entry_c.y))
				act["coord"] = entry_c
			else:
				var goal_c: Vector2i = nodes[randi() % nodes.size()]
				var hops := find_graph_path(edges, cur_coord, goal_c)
				if hops.is_empty():
					# Jump gently to another connected branch via nearest road/water node
					var neighbor_list: Array = adj.get(cur_coord, [])
					if not neighbor_list.is_empty():
						var pick: Vector2i = neighbor_list[randi() % neighbor_list.size()]
						hops.append(pick)
				for h in hops:
					queue.append(HexMath.axial_to_pixel(h.x, h.y) + Vector2(randf_range(-10, 10), randf_range(-8, 8)))
				if not hops.is_empty():
					act["coord"] = hops[hops.size() - 1]
	else:
		var hc := _pick_home_coord(act["home_types"])
		queue.append(HexMath.axial_to_pixel(hc.x, hc.y) + Vector2(randf_range(-18, 18), randf_range(-14, 14)))
		act["coord"] = hc

	act["path_queue"] = queue


func try_tap_resident(world_pos: Vector2) -> Dictionary:
	var best_rid := ""
	var best_dist := TAP_RADIUS
	for rid in _actors.keys():
		var act: Dictionary = _actors[rid]
		var actor_pos := Vector2(act["pos"]) + Vector2(0, -18)
		var d := actor_pos.distance_to(world_pos)
		if d < best_dist:
			best_dist = d
			best_rid = String(rid)
	if best_rid.is_empty():
		return {}

	var act: Dictionary = _actors[best_rid]
	var holder: Node2D = act["node"]
	var rdef := GameData.get_resident(best_rid)
	var quote := pick_greeting_quote(rdef, _season_id, _is_night)
	var gift_type := ""
	var gift_amt := 0
	if float(act.get("gift_cd", 0.0)) <= 0.0:
		act["gift_cd"] = GIFT_COOLDOWN_SEC
		gift_amt = 1
		match best_rid:
			"res_villager_basket":
				gift_type = "grain"
			"res_villager_tea":
				gift_type = "tea"
			"res_egret":
				gift_type = "bamboo"
			"res_cat_orange":
				gift_type = "harmony"
			"res_traveler":
				gift_type = "tea"
			"res_snowfox":
				gift_type = "bamboo"
		if _state != null and gift_type in ["grain", "tea", "bamboo"]:
			_state.resources[gift_type] = mini(999, int(_state.resources.get(gift_type, 0)) + gift_amt)
			EventBus.village_updated.emit()

	# Cute greeting bounce animation
	var tw := holder.create_tween()
	tw.tween_property(holder, "scale", Vector2(1.22, 0.88), 0.09)
	tw.tween_property(holder, "scale", Vector2(0.95, 1.12), 0.11)
	tw.tween_property(holder, "scale", Vector2.ONE, 0.12)

	_bubble_data = {
		"rid": best_rid,
		"text": "%s\n%s" % [String(rdef.get("name", "")).split(" · ")[-1], quote],
		"life": BUBBLE_DURATION,
		"max_life": BUBBLE_DURATION,
		"has_heart": gift_amt > 0,
	}
	queue_redraw()
	resident_interacted.emit(best_rid, Vector2(act["pos"]), gift_type, gift_amt, quote)
	return {
		"resident_id": best_rid,
		"quote": quote,
		"gift_type": gift_type,
		"gift_amt": gift_amt,
		"world_pos": Vector2(act["pos"]),
	}


static func pick_greeting_quote(rdef: Dictionary, season_id: String, is_night: bool) -> String:
	var pool: Array[String] = []
	var base_q := String(rdef.get("quote", "「今天风真轻呀。」"))
	if not base_q.is_empty():
		pool.append(base_q)
	var sq_map: Dictionary = rdef.get("season_quotes", {})
	var sq := String(sq_map.get(season_id, ""))
	if not sq.is_empty():
		# Prioritize seasonal line so switching seasons feels immediately alive
		return sq if (is_night == false) else String(rdef.get("night_quote", sq))
	if is_night:
		var nq := String(rdef.get("night_quote", ""))
		if not nq.is_empty():
			return nq
	return pool[0] if not pool.is_empty() else "「今天风真轻呀。」"


func get_actor_positions() -> Dictionary:
	var out := {}
	for rid in _actors.keys():
		out[rid] = Vector2(_actors[rid]["pos"])
	return out


func _process(delta: float) -> void:
	for rid in _actors.keys():
		var act: Dictionary = _actors[rid]
		var holder: Node2D = act["node"]
		var sp: Sprite2D = act["sprite"]
		var bs := float(act["base_scale"])
		act["bob_t"] = float(act["bob_t"]) + delta * 5.2
		if float(act["gift_cd"]) > 0.0:
			act["gift_cd"] = maxf(0.0, float(act["gift_cd"]) - delta)

		if String(act["kind"]) == "napper":
			var breath := sin(float(act["bob_t"]) * 0.45) * 0.04
			sp.scale = Vector2(bs * (1.0 + breath), bs * (1.0 - breath))
			continue

		var pq: Array = act["path_queue"]
		var wait := float(act["wait"])
		if pq.is_empty():
			if wait > 0.0:
				act["wait"] = wait - delta
				sp.position.y = -18.0 + sin(float(act["bob_t"]) * 0.5) * 1.5
			else:
				_plan_next_path(act)
				if (act["path_queue"] as Array).is_empty():
					act["wait"] = randf_range(1.6, 3.2)
			continue

		var target: Vector2 = pq[0]
		var pos := Vector2(act["pos"])
		var diff := target - pos
		var dist := diff.length()
		if dist < 6.0:
			pq.pop_front()
			if pq.is_empty():
				act["wait"] = randf_range(1.5, 3.6)
				sp.position.y = -18.0
			continue

		var step := minf(dist, float(act["speed"]) * delta)
		pos += diff.normalized() * step
		act["pos"] = pos
		holder.position = pos
		sp.flip_h = diff.x < -1.0
		sp.position.y = -18.0 - absf(sin(float(act["bob_t"]))) * 4.5

	if not _bubble_data.is_empty():
		_bubble_data["life"] = float(_bubble_data["life"]) - delta
		if float(_bubble_data["life"]) <= 0.0:
			_bubble_data.clear()

	# Viewport-following seasonal particles / fireflies
	for p in _particles:
		var vel := Vector2(p["vel"])
		p["phase"] = float(p["phase"]) + delta * 1.8
		var pos := Vector2(p["pos"])
		if _is_night:
			pos += Vector2(sin(float(p["phase"])) * 16.0, cos(float(p["phase"]) * 0.7) * 12.0) * delta
		elif _season_id == "winter":
			pos += Vector2(sin(float(p["phase"]) * 0.8) * 14.0, vel.y * 0.75) * delta
		else:
			pos += vel * delta

		if not _view_rect.has_point(pos):
			if pos.x > _view_rect.end.x or pos.x < _view_rect.position.x:
				pos.x = _view_rect.position.x + fposmod(pos.x - _view_rect.position.x, _view_rect.size.x)
			if pos.y > _view_rect.end.y or pos.y < _view_rect.position.y:
				pos.y = _view_rect.position.y + fposmod(pos.y - _view_rect.position.y, _view_rect.size.y)
		p["pos"] = pos
	queue_redraw()


func _draw() -> void:
	var pcol: Color = SEASON_PARTICLE_COLORS.get(_season_id, SEASON_PARTICLE_COLORS["spring"])
	for p in _particles:
		var pos := Vector2(p["pos"])
		var sz := float(p["size"])
		if _is_night:
			var pulse := 0.45 + 0.55 * absf(sin(float(p["phase"])))
			if _tex_glow != null:
				draw_texture_rect(_tex_glow, Rect2(pos - Vector2(sz * 4.0, sz * 4.0), Vector2(sz * 8.0, sz * 8.0)), false, Color(0.95, 0.92, 0.45, 0.55 * pulse))
			draw_circle(pos, sz * 0.65, Color(1.0, 0.96, 0.65, 0.9 * pulse))
		elif _season_id == "autumn":
			# Subtle falling diamond maple leaf silhouette
			var rot := float(p["phase"]) * 0.8
			var dir := Vector2.from_angle(rot) * sz * 1.15
			var side := Vector2(-dir.y, dir.x) * 0.65
			draw_colored_polygon(PackedVector2Array([pos + dir, pos + side, pos - dir, pos - side]), pcol)
		elif _season_id == "winter":
			draw_circle(pos, sz * 0.72, pcol)
		else:
			draw_circle(pos, sz, pcol)

	# Cozy parchment speech bubble above interacted resident
	if not _bubble_data.is_empty():
		var rid := String(_bubble_data["rid"])
		if _actors.has(rid):
			var base_pos := Vector2(_actors[rid]["pos"]) + Vector2(0, -76)
			var alpha := clampf(float(_bubble_data["life"]) / 0.6, 0.0, 1.0)
			var font := ThemeDB.fallback_font
			if font != null:
				var txt := String(_bubble_data["text"])
				var lines := txt.split("\n")
				var max_w := 220.0
				var box_h := 54.0 if lines.size() > 1 else 36.0
				var rect := Rect2(base_pos - Vector2(max_w * 0.5, box_h), Vector2(max_w, box_h))
				draw_rect(rect, Color(0.99, 0.97, 0.91, 0.94 * alpha), true)
				draw_rect(rect, Color(0.55, 0.68, 0.56, 0.95 * alpha), false, 2.0)
				for li in range(lines.size()):
					var ly := rect.position.y + 21.0 + float(li) * 20.0
					var lcol := Color(0.18, 0.34, 0.24, alpha) if li == 0 else Color(0.24, 0.20, 0.16, alpha)
					draw_string(font, Vector2(rect.position.x + 8.0, ly), lines[li], HORIZONTAL_ALIGNMENT_CENTER, max_w - 16.0, 13 if li > 0 else 14, lcol)
				if bool(_bubble_data.get("has_heart", false)):
					var rise := (BUBBLE_DURATION - float(_bubble_data["life"])) * 10.0
					var hc := Vector2(rect.end.x - 14.0, rect.position.y - 6.0 - minf(rise, 18.0))
					var hcol := Color(0.92, 0.44, 0.42, alpha)
					draw_circle(hc + Vector2(-4, 0), 4.2, hcol)
					draw_circle(hc + Vector2(4, 0), 4.2, hcol)
					draw_colored_polygon(PackedVector2Array([hc + Vector2(-8, 1), hc + Vector2(8, 1), hc + Vector2(0, 10)]), hcol)
