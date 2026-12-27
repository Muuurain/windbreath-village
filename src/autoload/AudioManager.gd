extends Node
## Gentle pastoral multi-layer audio manager:
## acoustic chamber BGM (v02) + seasonal/brook ambient + optional rain layer + pooled UI/tile SFX.
## Uses SFX_ASSET_MAP so upgraded external Text-to-Audio v02/v01 assets activate seamlessly once delivered,
## falling back cleanly to existing legacy OGG files until then.

const SFX_POOL_SIZE := 8

const SFX_ASSET_MAP := {
	"sfx_ui_click": "res://assets/audio/sfx/sfx_ui_click_soft_oneshot_main_v02.ogg",
	"sfx_tile_select": "res://assets/audio/sfx/sfx_tile_select_wood_oneshot_main_v02.ogg",
	"sfx_tile_rotate": "res://assets/audio/sfx/sfx_tile_rotate_bamboo_oneshot_main_v02.ogg",
	"sfx_tile_place": "res://assets/audio/sfx/sfx_tile_place_earth_oneshot_main_v02.ogg",
	"sfx_edge_match": "res://assets/audio/sfx/sfx_edge_match_water_oneshot_main_v02.ogg",
	"sfx_synergy_chime": "res://assets/audio/sfx/sfx_synergy_chime_wind_oneshot_main_v02.ogg",
	"sfx_resource_pop": "res://assets/audio/sfx/sfx_resource_pop_drop_oneshot_main_v02.ogg",
	"sfx_resident_join": "res://assets/audio/sfx/sfx_resident_join_bell_oneshot_main_v02.ogg",
	"sfx_craft_wonder": "res://assets/audio/sfx/sfx_craft_wonder_chord_oneshot_main_v02.ogg",
	"sfx_chapter_clear": "res://assets/audio/sfx/sfx_chapter_clear_harp_oneshot_main_v02.ogg",
	"sfx_resident_pet_warm": "res://assets/audio/sfx/sfx_resident_pet_warm_oneshot_main_v01.ogg",
	"sfx_camera_shutter_soft": "res://assets/audio/sfx/sfx_camera_shutter_soft_oneshot_main_v01.ogg",
	"sfx_letter_open_paper": "res://assets/audio/sfx/sfx_letter_open_paper_oneshot_main_v01.ogg",
	"sfx_season_shift_chime": "res://assets/audio/sfx/sfx_season_shift_chime_oneshot_main_v01.ogg",
}

const SFX_GAIN_SCALE := {
	"sfx_ui_click": 0.78,
	"sfx_tile_rotate": 1.15,
	"sfx_edge_match": 0.56,
	"sfx_resident_pet_warm": 0.50,
	"sfx_craft_wonder": 0.85,
	"sfx_camera_shutter_soft": 1.35,
}

const SEASON_AMBIENT_MAP := {
	"spring": "res://assets/audio/bgm/amb_village_brook_wind_loop_v02.ogg",
	"summer": "res://assets/audio/bgm/amb_village_brook_wind_loop_v02.ogg",
	"autumn": "res://assets/audio/bgm/amb_village_autumn_leaves_loop_main_v01.ogg",
	"winter": "res://assets/audio/bgm/amb_village_winter_snow_loop_main_v01.ogg",
}

const SEASON_AMBIENT_GAIN := {
	"spring": 0.68,
	"summer": 0.68,
	"autumn": 0.68,
	"winter": 0.72,
}

var _bgm_player: AudioStreamPlayer
var _brook_player: AudioStreamPlayer
var _rain_player: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0
var _sfx_cache: Dictionary = {}
var _current_season_id: String = "spring"
var _current_season_amb_path: String = ""


func _ready() -> void:
	_bgm_player = AudioStreamPlayer.new()
	_brook_player = AudioStreamPlayer.new()
	_rain_player = AudioStreamPlayer.new()
	add_child(_bgm_player)
	add_child(_brook_player)
	add_child(_rain_player)

	for _i in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_sfx_pool.append(p)

	EventBus.sfx_requested.connect(_on_sfx_requested)
	EventBus.audio_volumes_changed.connect(apply_volumes)

	_start_ambient_loops()
	apply_volumes()


func _exit_tree() -> void:
	for p in [_bgm_player, _brook_player, _rain_player]:
		if p != null:
			p.stop()
			p.stream = null
	for sp in _sfx_pool:
		sp.stop()
		sp.stream = null
	_sfx_cache.clear()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_set_paused(true)
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_set_paused(false)


func _set_paused(p: bool) -> void:
	for pl in [_bgm_player, _brook_player, _rain_player]:
		if pl != null:
			pl.stream_paused = p


func _start_ambient_loops() -> void:
	# Prefer the smoothed 80s pastoral v02 master; fall back to the legacy 16s synth loop.
	var bgm_path := "res://assets/audio/bgm/bgm_village_pastoral_loop_main_v02.ogg"
	if not ResourceLoader.exists(bgm_path):
		bgm_path = "res://assets/audio/bgm/bgm_pastoral_loop.ogg"
	if ResourceLoader.exists(bgm_path):
		var s1 := load(bgm_path)
		if s1 is AudioStreamOggVorbis:
			(s1 as AudioStreamOggVorbis).loop = true
		_bgm_player.stream = s1
		_bgm_player.play()

	var brook_path := "res://assets/audio/bgm/amb_village_brook_wind_loop_v02.ogg"
	if not ResourceLoader.exists(brook_path):
		brook_path = "res://assets/audio/bgm/amb_brook_loop.ogg"
	if ResourceLoader.exists(brook_path):
		var s2 := load(brook_path)
		if s2 is AudioStreamOggVorbis:
			(s2 as AudioStreamOggVorbis).loop = true
		_brook_player.stream = s2
		_current_season_amb_path = brook_path
		_brook_player.play()

	var rain_path := "res://assets/audio/bgm/amb_village_rain_breeze_loop_v02.ogg"
	if not ResourceLoader.exists(rain_path):
		rain_path = "res://assets/audio/bgm/amb_rain_chime_loop.ogg"
	if ResourceLoader.exists(rain_path):
		var s3 := load(rain_path)
		if s3 is AudioStreamOggVorbis:
			(s3 as AudioStreamOggVorbis).loop = true
		_rain_player.stream = s3
		_rain_player.play()


func apply_volumes() -> void:
	var bgm_v := float(SaveManager.get_setting("bgm_volume", 0.65))
	var amb_v := float(SaveManager.get_setting("amb_volume", 0.60))
	var rain_on := bool(SaveManager.get_setting("rain_enabled", false))

	# v02/v01 ambients are already mastered ~11-12 dB below BGM (-29..-30 LUFS vs -17.8 LUFS),
	# so per-season multipliers preserve a warm ~10 dB background cushion under BGM.
	var amb_gain := float(SEASON_AMBIENT_GAIN.get(_current_season_id, 0.68))
	_bgm_player.volume_db = -80.0 if bgm_v <= 0.01 else linear_to_db(bgm_v * 0.55)
	_brook_player.volume_db = -80.0 if amb_v <= 0.01 else linear_to_db(amb_v * amb_gain)
	_rain_player.volume_db = -80.0 if (not rain_on or amb_v <= 0.01) else linear_to_db(amb_v * 0.62)


func set_season_ambient(season_id: String) -> void:
	_current_season_id = season_id if SEASON_AMBIENT_MAP.has(season_id) else "spring"
	var desired := String(SEASON_AMBIENT_MAP.get(_current_season_id, SEASON_AMBIENT_MAP["spring"]))
	if not ResourceLoader.exists(desired):
		desired = "res://assets/audio/bgm/amb_village_brook_wind_loop_v02.ogg"
	if desired == _current_season_amb_path or _brook_player == null or not ResourceLoader.exists(desired):
		apply_volumes()
		return
	var s := load(desired)
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
	_current_season_amb_path = desired
	_brook_player.stream = s
	_brook_player.play()
	apply_volumes()


func resolve_sfx_path(sfx_id: String) -> String:
	var mapped := String(SFX_ASSET_MAP.get(sfx_id, ""))
	if not mapped.is_empty() and ResourceLoader.exists(mapped):
		return mapped
	var legacy := "res://assets/audio/sfx/%s.ogg" % sfx_id
	if ResourceLoader.exists(legacy):
		return legacy
	return ""


func _on_sfx_requested(sfx_id: String, pitch_jitter: float) -> void:
	var sfx_v := float(SaveManager.get_setting("sfx_volume", 0.80))
	if sfx_v <= 0.01:
		return
	var path := resolve_sfx_path(sfx_id)
	if path.is_empty():
		return
	if not _sfx_cache.has(path):
		_sfx_cache[path] = load(path)
	var stream: AudioStream = _sfx_cache[path]
	if stream == null:
		return
	var p := _sfx_pool[_sfx_cursor]
	_sfx_cursor = (_sfx_cursor + 1) % _sfx_pool.size()
	p.stream = stream
	var gain_mul := float(SFX_GAIN_SCALE.get(sfx_id, 1.0))
	p.volume_db = linear_to_db(sfx_v * 0.72 * gain_mul)
	p.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter) if pitch_jitter > 0.0 else 1.0
	p.play()
