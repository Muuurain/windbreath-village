class_name HexTileNode
extends Node2D
## Visual representation of a single flat-top hexagonal tile on the 2.5D map:
## base meadow hex texture + seamless edge-matched river/road splines +
## Nanobanana prop/landmark sprite with optional wind-sway & lantern glow.

var q: int = 0
var r: int = 0
var tile_id: String = ""
var rot: int = 0
var is_preview: bool = false

const FX_FRAME_INTERVAL := 1.0 / 24.0 # Throttle ambient redraws to ~24 Hz for mobile battery

var _base_sprite: Sprite2D
var _channel_layer: _ChannelDrawer
var _prop_sprite: Sprite2D
var _lantern_glow: Sprite2D
var _syn_badge: Sprite2D
var _ambient_layer: _AmbientFxDrawer
var _edges: Array[String] = []
var _is_water: bool = false
var _ripple_t: float = -1.0
var _fx_accum: float = 0.0
var _in_viewport: bool = true


func setup(p_q: int, p_r: int, p_tile_id: String, p_rot: int, p_preview: bool = false) -> void:
	q = p_q
	r = p_r
	tile_id = p_tile_id
	rot = ((p_rot % 6) + 6) % 6
	is_preview = p_preview
	position = HexMath.axial_to_pixel(q, r)
	z_index = q + r * 2

	_clear_children()
	_build_visuals()


func _clear_children() -> void:
	for c in get_children():
		c.queue_free()
	_base_sprite = null
	_channel_layer = null
	_prop_sprite = null
	_lantern_glow = null
	_syn_badge = null
	_ambient_layer = null


func _build_visuals() -> void:
	var tdef := GameData.get_tile(tile_id)
	if tdef.is_empty():
		return

	_edges = HexMath.rotated_edges(tdef.get("edges", []), rot)
	_is_water = bool(tdef.get("is_water", false))

	# 1. Base Hex Texture
	var base_path := String(tdef.get("base_tex", "res://assets/art/tiles/hex_base_grass.png"))
	if ResourceLoader.exists(base_path):
		_base_sprite = Sprite2D.new()
		_base_sprite.texture = load(base_path)
		add_child(_base_sprite)

	# 2. Custom River / Road Channel Overlay (aligned to exact 60° edge midpoints)
	_channel_layer = _ChannelDrawer.new(_edges, _is_water, tile_id in ["tile_pond", "tile_lotus_stream"])
	add_child(_channel_layer)

	# 3. Prop or Wonder Landmark Sprite
	var prop_path := String(tdef.get("prop_tex", ""))
	if not prop_path.is_empty() and ResourceLoader.exists(prop_path):
		_prop_sprite = Sprite2D.new()
		_prop_sprite.texture = load(prop_path)
		var is_wonder := String(tdef.get("category", "")) == "wonder" or tile_id == "tile_road_cottage"
		_prop_sprite.scale = Vector2.ONE * (0.74 if is_wonder else 0.72)
		_prop_sprite.position = Vector2(0, -24 if is_wonder else -12)

		if bool(tdef.get("sway", false)) and ResourceLoader.exists("res://assets/shaders/wind_sway.gdshader"):
			var smat := ShaderMaterial.new()
			smat.shader = load("res://assets/shaders/wind_sway.gdshader")
			smat.set_shader_parameter("phase_offset", float(q * 1.7 + r * 2.3))
			_prop_sprite.material = smat
		elif tile_id in ["tile_pond", "tile_lotus_stream"] and ResourceLoader.exists("res://assets/shaders/river_flow.gdshader"):
			var wmat := ShaderMaterial.new()
			wmat.shader = load("res://assets/shaders/river_flow.gdshader")
			_prop_sprite.material = wmat

		add_child(_prop_sprite)

	# 4. Warm Lantern Halo (for cottages & wonders, shines softly at dusk/night)
	if bool(tdef.get("has_lantern", false)) and ResourceLoader.exists("res://assets/art/ui/glow_soft.png"):
		_lantern_glow = Sprite2D.new()
		_lantern_glow.texture = load("res://assets/art/ui/glow_soft.png")
		_lantern_glow.scale = Vector2.ONE * 1.9
		_lantern_glow.position = Vector2(0, -14)
		_lantern_glow.modulate = Color(1.0, 0.80, 0.36, 0.15)
		if ResourceLoader.exists("res://assets/shaders/lantern_glow.gdshader"):
			var lmat := ShaderMaterial.new()
			lmat.shader = load("res://assets/shaders/lantern_glow.gdshader")
			_lantern_glow.material = lmat
		add_child(_lantern_glow)

	# 5. Subtle Synergy Star Badge
	if not is_preview and ResourceLoader.exists("res://assets/art/ui/glow_soft.png"):
		_syn_badge = Sprite2D.new()
		_syn_badge.texture = load("res://assets/art/ui/glow_soft.png")
		_syn_badge.scale = Vector2.ONE * 0.36
		_syn_badge.position = Vector2(68, -48)
		_syn_badge.modulate = Color(1.0, 0.90, 0.35, 0.85)
		_syn_badge.visible = false
		add_child(_syn_badge)

	if is_preview:
		modulate = Color(1.0, 1.0, 1.0, 0.84)
	else:
		# Lightweight living ambient micro-effects (smoke, steam, waterwheel splash, ripple)
		var fx_kind := ""
		if tile_id in ["tile_road_cottage", "wonder_teahouse"]:
			fx_kind = "smoke"
		elif tile_id == "wonder_hotspring":
			fx_kind = "steam"
		elif tile_id == "wonder_watermill":
			fx_kind = "splash"
		_ambient_layer = _AmbientFxDrawer.new(fx_kind)
		_ambient_layer.z_index = 4
		add_child(_ambient_layer)


func set_synergy_active(active: bool) -> void:
	if _syn_badge != null:
		_syn_badge.visible = active


func set_lantern_power(power: float) -> void:
	if _lantern_glow != null:
		_lantern_glow.modulate.a = clampf(power * 0.55, 0.08, 0.90)
		if _lantern_glow.material is ShaderMaterial:
			(_lantern_glow.material as ShaderMaterial).set_shader_parameter("intensity", power)


func set_in_viewport(visible_on_screen: bool) -> void:
	_in_viewport = visible_on_screen


func play_place_anim() -> void:
	_ripple_t = 0.0
	if _ambient_layer != null:
		_ambient_layer.trigger_ripple()
	scale = Vector2(0.55, 0.55)
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.07, 1.07), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "scale", Vector2.ONE, 0.12)


func _process(delta: float) -> void:
	if is_preview or not is_visible_in_tree() or not _in_viewport:
		return
	var need_river := (_channel_layer != null and _channel_layer.has_rivers())
	var need_fx := (_ambient_layer != null and _ambient_layer.needs_tick())
	if not need_river and not need_fx:
		return
	_fx_accum += delta
	if _fx_accum < FX_FRAME_INTERVAL:
		return
	var step := _fx_accum
	_fx_accum = 0.0
	if need_river:
		_channel_layer.advance_phase(step)
	if need_fx:
		_ambient_layer.advance(step)


class _ChannelDrawer extends Node2D:
	var _edges: Array[String]
	var _is_water: bool
	var _is_pond: bool
	var _phase: float = 0.0
	var _has_river: bool = false

	func _init(edges: Array[String], is_water: bool, is_pond: bool) -> void:
		_edges = edges
		_is_water = is_water
		_is_pond = is_pond
		for e in edges:
			if e == "river":
				_has_river = true
				break

	func has_rivers() -> bool:
		return _has_river

	func advance_phase(delta: float) -> void:
		_phase += delta * 1.1
		queue_redraw()

	func _draw() -> void:
		var river_pts: Array[Vector2] = []
		var road_pts: Array[Vector2] = []
		for i in range(6):
			var mp := HexMath.edge_midpoint(i, HexMath.HEX_RADIUS)
			if _edges[i] == "river":
				river_pts.append(mp)
			elif _edges[i] == "road":
				road_pts.append(mp)

		if not river_pts.is_empty():
			_draw_channel_set(river_pts, Color(0.32, 0.64, 0.68, 0.92), Color(0.45, 0.82, 0.90, 0.96), Color(0.84, 0.97, 1.0, 0.65), 34.0)
			if _is_water and not _is_pond and river_pts.size() != 2:
				draw_circle(Vector2.ZERO, 17.0, Color(0.45, 0.82, 0.90, 0.96))
			# Gentle animated flowing sparkle dashes along river curves
			for idx in range(river_pts.size()):
				var p_end := river_pts[idx]
				for k in range(2):
					var t := fposmod(_phase * 0.35 + float(k) * 0.5 + float(idx) * 0.17, 1.0)
					var pos := Vector2.ZERO.lerp(p_end, t)
					var dir := p_end.normalized()
					draw_line(pos - dir * 7.0, pos + dir * 7.0, Color(0.95, 0.99, 1.0, 0.55 * sin(t * PI)), 3.0, true)

		if not road_pts.is_empty():
			_draw_channel_set(road_pts, Color(0.64, 0.54, 0.40, 0.88), Color(0.91, 0.84, 0.70, 0.95), Color(0.98, 0.94, 0.86, 0.55), 22.0)

	func _draw_channel_set(pts: Array[Vector2], bank_col: Color, fill_col: Color, hi_col: Color, width: float) -> void:
		if pts.size() == 2:
			_draw_curved_band(pts[0], Vector2.ZERO, pts[1], bank_col, width + 6.0)
			_draw_curved_band(pts[0], Vector2.ZERO, pts[1], fill_col, width)
			_draw_curved_band(pts[0], Vector2.ZERO, pts[1], hi_col, width * 0.28)
		else:
			for p in pts:
				draw_line(Vector2.ZERO, p, bank_col, width + 6.0, true)
			for p in pts:
				draw_line(Vector2.ZERO, p, fill_col, width, true)
			for p in pts:
				draw_line(Vector2.ZERO, p, hi_col, width * 0.28, true)
			draw_circle(Vector2.ZERO, width * 0.52, fill_col)

	func _draw_curved_band(a: Vector2, ctrl: Vector2, b: Vector2, col: Color, w: float) -> void:
		var segs := 10
		var poly := PackedVector2Array()
		for i in range(segs + 1):
			var t := float(i) / float(segs)
			var u := 1.0 - t
			poly.append(u * u * a + 2.0 * u * t * ctrl + t * t * b)
		draw_polyline(poly, col, w, true)


class _AmbientFxDrawer extends Node2D:
	var _kind: String = ""
	var _t: float = 0.0
	var _ripple: float = -1.0

	func _init(kind: String) -> void:
		_kind = kind
		_t = randf() * 10.0

	func trigger_ripple() -> void:
		_ripple = 0.0
		queue_redraw()

	func needs_tick() -> bool:
		return (not _kind.is_empty()) or _ripple >= 0.0

	func advance(delta: float) -> void:
		_t += delta
		if _ripple >= 0.0:
			_ripple += delta
			if _ripple >= 0.55:
				_ripple = -1.0
		queue_redraw()

	func _draw() -> void:
		if _kind == "smoke":
			for i in range(3):
				var p := fposmod(_t * 0.45 + float(i) * 0.33, 1.0)
				var pos := Vector2(22.0 + sin(p * 4.5 + float(i)) * 8.0, -56.0 - p * 40.0)
				draw_circle(pos, 5.0 + p * 8.0, Color(0.98, 0.96, 0.90, 0.38 * (1.0 - p)))
		elif _kind == "steam":
			for i in range(4):
				var p := fposmod(_t * 0.38 + float(i) * 0.25, 1.0)
				var pos := Vector2(-22.0 + float(i) * 14.0 + sin(p * 3.8 + float(i)) * 7.0, -10.0 - p * 44.0)
				draw_circle(pos, 7.0 + p * 10.0, Color(0.97, 0.99, 1.0, 0.32 * sin(p * PI)))
		elif _kind == "splash":
			for i in range(3):
				var p := fposmod(_t * 1.4 + float(i) * 0.33, 1.0)
				var pos := Vector2(18.0 + float(i - 1) * 9.0, 6.0 - sin(p * PI) * 14.0)
				draw_circle(pos, 3.0 + (1.0 - p) * 2.5, Color(0.92, 0.98, 1.0, 0.65 * (1.0 - p)))
		if _ripple >= 0.0:
			var rp := _ripple / 0.55
			var rad := HexMath.HEX_RADIUS * (0.72 + rp * 0.52)
			var pts := PackedVector2Array()
			for pt in HexMath.hex_polygon(rad):
				pts.append(pt)
			pts.append(pts[0])
			draw_polyline(pts, Color(1.0, 0.92, 0.52, 0.85 * (1.0 - rp)), 5.0 * (1.0 - rp * 0.6), true)
