extends Node
## Persistent progression & auto-save manager for Windbreath Village.
## Handles meta progression (completed chapters, postcards, resident almanac, settings)
## as well as chapter resume and endless Zen sandbox persistence.

const META_PATH := "user://windbreath_meta.json"
const RESUME_PATH := "user://windbreath_chapter_resume.json"
const LEGACY_ZEN_PATH := "user://windbreath_zen_village.json"
const ZEN_SLOT_COUNT := 3

var meta_data: Dictionary = {}


func _ready() -> void:
	load_meta()
	_migrate_legacy_zen_if_needed()


func _zen_slot_path(slot_idx: int) -> String:
	return "user://windbreath_zen_slot_%d.json" % clampi(slot_idx, 0, ZEN_SLOT_COUNT - 1)


func _migrate_legacy_zen_if_needed() -> void:
	var slot0 := _zen_slot_path(0)
	if FileAccess.file_exists(LEGACY_ZEN_PATH) and not FileAccess.file_exists(slot0):
		var src := FileAccess.open(LEGACY_ZEN_PATH, FileAccess.READ)
		if src != null:
			var raw := src.get_as_text()
			var dst := FileAccess.open(slot0, FileAccess.WRITE)
			if dst != null:
				dst.store_string(raw)


func _default_meta() -> Dictionary:
	return {
		"completed_chapters": [],
		"unlocked_postcards": [],
		"unlocked_residents": [],
		"total_tiles_placed": 0,
		"best_zen_harmony": 0,
		"wishes_fulfilled": 0,
		"wish_history": [],
		"tutorial_seen": false,
		"settings": {
			"bgm_volume": 0.65,
			"amb_volume": 0.60,
			"sfx_volume": 0.80,
			"rain_enabled": false,
			"haptics": true,
		},
	}


func load_meta() -> void:
	if not FileAccess.file_exists(META_PATH):
		meta_data = _default_meta()
		save_meta()
		return
	var f := FileAccess.open(META_PATH, FileAccess.READ)
	if f == null:
		meta_data = _default_meta()
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		meta_data = _default_meta()
		for k in (parsed as Dictionary).keys():
			if k == "settings" and parsed["settings"] is Dictionary:
				for sk in (parsed["settings"] as Dictionary).keys():
					meta_data["settings"][sk] = parsed["settings"][sk]
			else:
				meta_data[k] = parsed[k]
	else:
		meta_data = _default_meta()


func save_meta() -> void:
	var f := FileAccess.open(META_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(meta_data, "\t"))


func get_setting(key: String, default_val: Variant = null) -> Variant:
	var settings: Dictionary = meta_data.get("settings", {})
	return settings.get(key, default_val)


func set_setting(key: String, val: Variant) -> void:
	if not meta_data.has("settings"):
		meta_data["settings"] = {}
	meta_data["settings"][key] = val
	save_meta()
	EventBus.audio_volumes_changed.emit()


func is_chapter_unlocked(index_num: int) -> bool:
	if index_num <= 1:
		return true
	var prev_id := "ch_%02d" % (index_num - 1)
	return (meta_data.get("completed_chapters", []) as Array).has(prev_id)


func is_chapter_completed(ch_id: String) -> bool:
	return (meta_data.get("completed_chapters", []) as Array).has(ch_id)


func record_tile_placed(state: VillageState) -> void:
	meta_data["total_tiles_placed"] = int(meta_data.get("total_tiles_placed", 0)) + 1
	var res_arr: Array = meta_data.get("unlocked_residents", [])
	for r in state.unlocked_residents:
		if not res_arr.has(r):
			res_arr.append(r)
	meta_data["unlocked_residents"] = res_arr
	if state.mode == "zen":
		meta_data["best_zen_harmony"] = maxi(int(meta_data.get("best_zen_harmony", 0)), state.harmony)
	save_meta()


func record_chapter_complete(ch_id: String, postcard_id: String, state: VillageState) -> void:
	var chs: Array = meta_data.get("completed_chapters", [])
	if not chs.has(ch_id):
		chs.append(ch_id)
	meta_data["completed_chapters"] = chs

	var pcs: Array = meta_data.get("unlocked_postcards", [])
	if not postcard_id.is_empty() and not pcs.has(postcard_id):
		pcs.append(postcard_id)
	meta_data["unlocked_postcards"] = pcs

	record_tile_placed(state)


func record_wish_fulfilled(wish: Dictionary = {}) -> void:
	meta_data["wishes_fulfilled"] = int(meta_data.get("wishes_fulfilled", 0)) + 1
	if not wish.is_empty():
		var hist: Array = meta_data.get("wish_history", [])
		hist.push_front({
			"id": String(wish.get("id", "")),
			"resident_id": String(wish.get("resident_id", "")),
			"title": String(wish.get("title", "山间来信")),
			"body": String(wish.get("body", "")),
			"season_id": String(wish.get("season_id", "spring")),
		})
		while hist.size() > 30:
			hist.pop_back()
		meta_data["wish_history"] = hist
	save_meta()


func rename_zen_slot(slot_idx: int, new_title: String) -> bool:
	var st := load_session(true, slot_idx)
	if st == null:
		return false
	var cleaned := new_title.strip_edges()
	if cleaned.is_empty():
		return false
	st.zen_title = cleaned.substr(0, 14)
	save_session(st)
	return true


func set_zen_auto_season(slot_idx: int, on: bool) -> bool:
	var st := load_session(true, slot_idx)
	if st == null:
		return false
	st.auto_season = on
	save_session(st)
	return true


func save_session(state: VillageState) -> void:
	if state == null:
		return
	var path := _zen_slot_path(state.zen_slot) if state.mode == "zen" else RESUME_PATH
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(state.to_dict()))


func has_chapter_resume() -> bool:
	return FileAccess.file_exists(RESUME_PATH)


func has_zen_save(slot_idx: int = -1) -> bool:
	if slot_idx >= 0:
		return FileAccess.file_exists(_zen_slot_path(slot_idx))
	for i in range(ZEN_SLOT_COUNT):
		if FileAccess.file_exists(_zen_slot_path(i)):
			return true
	return FileAccess.file_exists(LEGACY_ZEN_PATH)


func list_zen_slots() -> Array[Dictionary]:
	_migrate_legacy_zen_if_needed()
	var out: Array[Dictionary] = []
	for i in range(ZEN_SLOT_COUNT):
		var path := _zen_slot_path(i)
		if not FileAccess.file_exists(path):
			out.append({"slot": i, "exists": false, "title": "画卷槽 %d" % (i + 1), "tiles": 0, "harmony": 0, "season_id": "spring"})
			continue
		var st := load_session(true, i)
		if st == null:
			out.append({"slot": i, "exists": false, "title": "画卷槽 %d" % (i + 1), "tiles": 0, "harmony": 0, "season_id": "spring"})
		else:
			out.append({
				"slot": i,
				"exists": true,
				"title": st.zen_title if not st.zen_title.is_empty() else "画卷槽 %d" % (i + 1),
				"tiles": st.board.size(),
				"harmony": st.harmony,
				"season_id": st.season_id,
				"auto_season": st.auto_season,
			})
	return out


func load_session(is_zen: bool, slot_idx: int = 0) -> VillageState:
	if is_zen:
		_migrate_legacy_zen_if_needed()
	var path := _zen_slot_path(slot_idx) if is_zen else RESUME_PATH
	if not FileAccess.file_exists(path):
		return null
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		return null
	var st := VillageState.new()
	st.from_dict(parsed as Dictionary)
	if is_zen:
		st.zen_slot = clampi(slot_idx, 0, ZEN_SLOT_COUNT - 1)
	return st


func clear_chapter_resume() -> void:
	if FileAccess.file_exists(RESUME_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RESUME_PATH))


func clear_zen_save(slot_idx: int = -1) -> void:
	if slot_idx >= 0:
		var p := _zen_slot_path(slot_idx)
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
		return
	for i in range(ZEN_SLOT_COUNT):
		var p := _zen_slot_path(i)
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	if FileAccess.file_exists(LEGACY_ZEN_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(LEGACY_ZEN_PATH))


func is_tutorial_seen() -> bool:
	return bool(meta_data.get("tutorial_seen", false))


func set_tutorial_seen(seen: bool = true) -> void:
	meta_data["tutorial_seen"] = seen
	save_meta()
