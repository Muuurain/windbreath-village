class_name MainController
extends Node
## Root coordinator for Windbreath Village: manages MainMenu, ChapterSelect, Almanac,
## interactive 2.5D VillageWorld, SkyBackdrop mood gradient, and GameHud.

@onready var sky_rect: ColorRect = $SkyLayer/SkyRect
@onready var world: VillageWorld = $VillageWorld
@onready var hud: GameHud = $GameHud
@onready var ui_layer: CanvasLayer = $UiLayer

var _state: VillageState
var _menu: MainMenu
var _chapters: ChapterSelectScreen
var _almanac: AlmanacScreen
var _guide: GameplayGuideModal
var _wish_modal: WishLetterModal
var _active_tile_id: String = ""
var _active_mode: String = "hand" # "hand" | "wonder"
var _active_hand_idx: int = 0
var _hand_rots: Array[int] = [0, 0, 0]
var _wonder_rot: int = 0
var _active_rot: int = 0


func _ready() -> void:
	_instantiate_menus()
	_connect_signals()
	_show_menu()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if _state != null and world.visible:
			SaveManager.save_session(_state)


func _instantiate_menus() -> void:
	_menu = MainMenu.new()
	_chapters = ChapterSelectScreen.new()
	_almanac = AlmanacScreen.new()
	_guide = GameplayGuideModal.new()
	_wish_modal = WishLetterModal.new()
	for w in [_menu, _chapters, _almanac, _guide, _wish_modal]:
		ui_layer.add_child(w)


func _connect_signals() -> void:
	_menu.resume_chapter_requested.connect(_on_resume_chapter)
	_menu.open_chapters_requested.connect(func():
		_menu.visible = false
		_chapters.open()
	)
	_menu.open_zen_requested.connect(_on_open_zen)
	_menu.open_almanac_requested.connect(func():
		_menu.visible = false
		_almanac.open()
	)
	_menu.open_guide_requested.connect(func(): _guide.open(0))

	_chapters.back_requested.connect(_show_menu)
	_chapters.chapter_selected.connect(_start_chapter)
	_almanac.back_requested.connect(_show_menu)
	_almanac.open_guide_requested.connect(func(): _guide.open(0))
	_guide.replay_tutorial_requested.connect(_on_replay_tutorial)

	hud.hand_selected.connect(_on_hand_selected)
	hud.hand_cycled.connect(_on_hand_cycled)
	hud.wonder_selected.connect(_on_wonder_selected)
	hud.rotate_requested.connect(_on_rotate)
	hud.confirm_place_requested.connect(_on_confirm_place)
	hud.undo_requested.connect(_on_undo)
	hud.recenter_requested.connect(func(): world.recenter_camera())
	hud.zoom_requested.connect(func(f: float): world.zoom_by(f))
	hud.mood_cycle_requested.connect(_on_cycle_mood)
	hud.season_cycle_requested.connect(_on_cycle_season)
	hud.wish_letter_requested.connect(_on_open_wish_letter)
	hud.next_chapter_requested.connect(_start_chapter)
	hud.restart_chapter_requested.connect(_on_restart_session)
	hud.exit_menu_requested.connect(_on_exit_to_menu)
	hud.guide_requested.connect(func(): _guide.open(0))
	hud.tutorial_replay_requested.connect(func(): hud.start_tutorial())
	hud.snapshot_requested.connect(_on_snapshot_requested)
	_wish_modal.claim_requested.connect(_on_claim_wish)

	world.input_blocked = func() -> bool:
		return hud.is_modal_open() or _guide.visible or _wish_modal.visible
	world.slot_previewed.connect(_on_slot_previewed)
	world.slot_confirmed.connect(_on_slot_confirmed)
	world.mood_applied.connect(_on_mood_applied)

	EventBus.resident_unlocked.connect(func(rid: String):
		var rname := String(GameData.get_resident(rid).get("name", ""))
		hud.show_toast("✨ 新伙伴入住：%s" % rname)
		EventBus.sfx_requested.emit("sfx_resident_join", 0.0)
	)
	EventBus.chapter_completed.connect(func(cid: String, pc_id: String):
		SaveManager.record_chapter_complete(cid, pc_id, _state)
		SaveManager.clear_chapter_resume()
		EventBus.sfx_requested.emit("sfx_chapter_clear", 0.0)
		hud.show_chapter_clear(cid, pc_id)
	)
	EventBus.village_updated.connect(func():
		if _state != null:
			hud.refresh_all()
	)


func _show_menu() -> void:
	world.visible = false
	hud.visible = false
	_chapters.visible = false
	_almanac.visible = false
	_guide.visible = false
	_wish_modal.visible = false
	_menu.refresh_ui()
	_menu.visible = true
	_on_mood_applied("afternoon")


func _start_chapter(ch_id: String) -> void:
	_state = VillageState.new()
	_state.start_chapter(ch_id)
	_enter_world()


func _on_resume_chapter() -> void:
	var loaded := SaveManager.load_session(false)
	if loaded == null:
		_chapters.open()
		return
	_state = loaded
	_enter_world()


func _on_open_zen(slot_idx: int = 0) -> void:
	var loaded := SaveManager.load_session(true, slot_idx)
	if loaded != null:
		_state = loaded
	else:
		_state = VillageState.new()
		_state.start_zen("afternoon", "spring", slot_idx, "桃源画卷 %d" % (slot_idx + 1))
	_enter_world()


func _enter_world() -> void:
	_menu.visible = false
	_chapters.visible = false
	_almanac.visible = false
	_guide.visible = false
	_wish_modal.visible = false
	world.visible = true
	hud.visible = true

	_active_mode = "hand"
	_active_hand_idx = 0
	_hand_rots = [0, 0, 0]
	_wonder_rot = 0
	_active_rot = 0
	_active_tile_id = _state.hand[0] if not _state.hand.is_empty() else "tile_meadow"

	world.bind_state(_state)
	world.set_season_visual(_state.season_id)
	AudioManager.set_season_ambient(_state.season_id)
	world.set_active_placement(_active_tile_id, _active_rot)
	hud.bind_state(_state)
	if not SaveManager.is_tutorial_seen():
		hud.start_tutorial()
	SaveManager.save_session(_state)


func _on_replay_tutorial() -> void:
	if world.visible and _state != null:
		hud.start_tutorial()
	else:
		_start_chapter("ch_01")
		hud.start_tutorial()


func _on_hand_selected(idx: int) -> void:
	if _state == null or idx < 0 or idx >= _state.hand.size():
		return
	_active_mode = "hand"
	_active_hand_idx = idx
	_active_tile_id = _state.hand[idx]
	_active_rot = _hand_rots[idx] if idx < _hand_rots.size() else 0
	EventBus.sfx_requested.emit("sfx_tile_select", 0.05)
	hud.set_active_rot(_active_rot)
	world.set_active_placement(_active_tile_id, _active_rot)
	hud.notify_tutorial_hand()


func _on_hand_cycled(idx: int) -> void:
	if _state == null:
		return
	_state.cycle_hand_slot(idx)
	if idx >= 0 and idx < _hand_rots.size():
		_hand_rots[idx] = 0
	if _active_mode == "hand" and _active_hand_idx == idx:
		_active_rot = 0
		_active_tile_id = _state.hand[idx]
		hud.set_active_rot(_active_rot)
		world.set_active_placement(_active_tile_id, _active_rot)
	hud.notify_tutorial_hand()
	SaveManager.save_session(_state)


func _on_wonder_selected(wonder_id: String) -> void:
	_active_mode = "wonder"
	_active_tile_id = wonder_id
	_active_rot = _wonder_rot
	EventBus.sfx_requested.emit("sfx_tile_select", 0.05)
	hud.set_active_rot(_active_rot)
	world.set_active_placement(_active_tile_id, _active_rot)


func _on_rotate() -> void:
	_active_rot = (_active_rot + 1) % 6
	if _active_mode == "hand" and _active_hand_idx < _hand_rots.size():
		_hand_rots[_active_hand_idx] = _active_rot
	elif _active_mode == "wonder":
		_wonder_rot = _active_rot
	EventBus.sfx_requested.emit("sfx_tile_rotate", 0.08)
	hud.set_active_rot(_active_rot)
	world.set_active_placement(_active_tile_id, _active_rot)
	hud.notify_tutorial_hand()


func _on_slot_previewed(_q: int, _r: int, preview: Dictionary) -> void:
	var tname := String(GameData.get_tile(_active_tile_id).get("name", ""))
	hud.show_preview_info(tname, preview)
	hud.notify_tutorial_preview()


func _on_slot_confirmed(q: int, r: int) -> void:
	if _state == null:
		return
	var res := {}
	if _active_mode == "wonder":
		res = _state.craft_wonder(_active_tile_id, q, r, _active_rot)
	else:
		res = _state.place_hand_tile(_active_hand_idx, q, r, _active_rot)
	if not bool(res.get("ok", false)):
		return

	UiStyles.trigger_haptic(22)
	var prev: Dictionary = res["preview"]
	var tags: Array = prev.get("synergy_tags", [])
	if _active_mode == "wonder":
		EventBus.sfx_requested.emit("sfx_craft_wonder", 0.0)
	elif not tags.is_empty():
		EventBus.sfx_requested.emit("sfx_synergy_chime", 0.04)
	elif int(prev.get("matched_rivers", 0)) > 0 or int(prev.get("matched_roads", 0)) > 0:
		EventBus.sfx_requested.emit("sfx_edge_match", 0.04)
	else:
		EventBus.sfx_requested.emit("sfx_tile_place", 0.06)

	var hgain := int(prev.get("harmony_gain", 0))
	var popup := "+%d 和煦" % hgain
	if not tags.is_empty():
		popup = "%s (+%d)" % [String(tags[0]), hgain]
	world.spawn_floating_label(HexMath.axial_to_pixel(q, r), popup, Color(1.0, 0.94, 0.48))

	world.sync_after_placement(q, r)
	hud.hide_preview()
	hud.notify_tutorial_placed()

	if _state.season_rotated_flag:
		_state.season_rotated_flag = false
		var sname := String(GameData.get_season(_state.season_id).get("name", "春樱"))
		EventBus.sfx_requested.emit("sfx_season_shift_chime", 0.02)
		world.set_season_visual(_state.season_id)
		world.apply_mood(_state.mood_id)
		AudioManager.set_season_ambient(_state.season_id)
		_on_mood_applied(_state.mood_id)
		hud.show_toast("时节流转，已步入【%s】" % sname)
	elif not _state.last_wish_notice.is_empty():
		hud.show_toast(_state.last_wish_notice)
		_state.last_wish_notice = ""

	# Reset to hand mode smoothly after crafting a wonder
	if _active_mode == "wonder":
		_active_mode = "hand"
		_active_hand_idx = 0
		_wonder_rot = 0
		hud._dock_tab = 0
		hud._selected_mode = "hand"
		hud._selected_hand_idx = 0
	elif _active_hand_idx >= 0 and _active_hand_idx < _hand_rots.size():
		_hand_rots[_active_hand_idx] = 0
	_active_rot = _hand_rots[_active_hand_idx] if _active_hand_idx < _hand_rots.size() else 0
	_active_tile_id = _state.hand[_active_hand_idx] if not _state.hand.is_empty() else "tile_meadow"
	hud.set_active_rot(_active_rot)
	world.set_active_placement(_active_tile_id, _active_rot)

	SaveManager.record_tile_placed(_state)
	SaveManager.save_session(_state)
	hud.refresh_all()


func _on_confirm_place() -> void:
	if world.has_active_preview():
		var c := world.get_preview_coord()
		_on_slot_confirmed(c.x, c.y)


func _on_undo() -> void:
	if _state == null:
		return
	if _state.undo_last_move():
		world.rebuild_board()
		world.clear_preview()
		hud.hide_preview()
		_active_mode = "hand"
		_active_hand_idx = 0
		_active_tile_id = _state.hand[0]
		world.set_active_placement(_active_tile_id, _active_rot)
		SaveManager.save_session(_state)
		hud.refresh_all()


func _on_cycle_mood() -> void:
	if _state == null:
		return
	var ids := ["morning", "afternoon", "sunset", "night"]
	var cur_i := ids.find(_state.mood_id)
	var next_id := String(ids[(cur_i + 1) % ids.size()])
	world.apply_mood(next_id)
	SaveManager.save_session(_state)
	hud.refresh_all()


func _on_cycle_season() -> void:
	if _state == null:
		return
	var ids := ["spring", "summer", "autumn", "winter"]
	var cur_i := ids.find(_state.season_id)
	var next_id := String(ids[(cur_i + 1) % ids.size()])
	_state.season_id = next_id
	EventBus.sfx_requested.emit("sfx_season_shift_chime", 0.02)
	world.set_season_visual(next_id)
	world.apply_mood(_state.mood_id)
	AudioManager.set_season_ambient(next_id)
	_on_mood_applied(_state.mood_id)
	SaveManager.save_session(_state)
	hud.refresh_all()


func _on_open_wish_letter() -> void:
	if _state == null or _state.active_wish.is_empty():
		return
	_wish_modal.open_wish(_state.active_wish)


func _on_claim_wish() -> void:
	if _state == null:
		return
	var res := _state.claim_active_wish()
	if not res.is_empty():
		var reward: Dictionary = res.get("reward", {})
		var finished: Dictionary = res.get("wish", {})
		SaveManager.record_wish_fulfilled(finished)
		SaveManager.save_session(_state)
		hud.show_toast("收到回礼：%s" % WishEngine.format_reward_text(reward))
		hud.refresh_all()


func _on_mood_applied(mood_id: String) -> void:
	var mdef := GameData.get_mood(mood_id)
	if sky_rect != null and not mdef.is_empty():
		var base_sky := Color(mdef["sky_top"])
		var sdef := GameData.get_season(_state.season_id if _state != null else "spring")
		var st := Color(sdef.get("sky_tint", Color.WHITE))
		var blended := Color(base_sky.r * st.r, base_sky.g * st.g, base_sky.b * st.b, 1.0)
		var tw := create_tween()
		tw.tween_property(sky_rect, "color", blended, 0.45)


func _on_restart_session() -> void:
	if _state == null:
		return
	if _state.mode == "zen":
		_state.start_zen(_state.mood_id, _state.season_id, _state.zen_slot, _state.zen_title)
	else:
		_state.start_chapter(_state.chapter_id)
	_enter_world()


func _on_snapshot_requested() -> void:
	EventBus.sfx_requested.emit("sfx_camera_shutter_soft", 0.0)
	hud.set_clean_bar_hidden_for_capture(true)
	await get_tree().process_frame
	await get_tree().process_frame
	var saved_path := ""
	var tex := get_viewport().get_texture()
	if tex != null:
		var img := tex.get_image()
		if img != null and not img.is_empty():
			var dir_path := ProjectSettings.globalize_path("user://snapshots")
			DirAccess.make_dir_recursive_absolute(dir_path)
			var stamp := Time.get_datetime_string_from_system(false, false).replace(":", "-").replace("T", "_")
			saved_path = "%s/village_%s.png" % [dir_path, stamp]
			img.save_png(saved_path)
	hud.set_clean_bar_hidden_for_capture(false)
	if not saved_path.is_empty():
		hud.show_toast("已留影：%s" % saved_path.get_file())
	else:
		hud.show_toast("当前渲染环境不支持截图保存")


func _on_exit_to_menu() -> void:
	if _state != null:
		SaveManager.save_session(_state)
	_show_menu()
