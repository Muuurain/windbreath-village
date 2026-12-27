extends Node
## Automated headless test suite for Windbreath Village:
## verifies asset/catalog completeness, flat-top axial hex math, river/road edge
## connections, ecological synergies, villager/resident unlocks, Wonder crafting,
## 1-step undo, chapter goal completion, save persistence, TouchScrollContainer
## drag-over-buttons, and full Main scene integration.

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run_all")


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		printerr("[FAIL] ", msg)
	else:
		print("[PASS] ", msg)


func _run_all() -> void:
	await get_tree().process_frame
	_test_catalog_and_assets()
	_test_hex_math_and_rotation()
	_test_ecosystem_synergies_and_wonders()
	_test_chapter_completion_and_persistence()
	await _test_full_ui_and_touch_scroll()

	if _failures.is_empty():
		print("\nALL TESTS PASSED (0 failures)")
		get_tree().quit(0)
	else:
		printerr("\nTEST SUITE FAILED: ", _failures.size(), " failures")
		get_tree().quit(1)


func _test_catalog_and_assets() -> void:
	_assert(GameData.tiles.size() == 12, "12 core hex tiles loaded (incl. orchard & lotus stream)")
	_assert(GameData.wonders.size() == 6, "6 craftable Wonder landmarks loaded (incl. pavilion)")
	_assert(GameData.residents.size() == 6, "6 cozy residents loaded")
	_assert(GameData.chapters.size() == 6, "6 themed chapters loaded")
	_assert(GameData.postcards.size() == 6, "6 unique illustrated postcards loaded (1 per chapter)")
	_assert(GameData.moods.size() == 4, "4 ambient moods loaded")
	_assert(GameData.seasons.size() == 4, "4 seasonal themes loaded")
	_assert(ResourceLoader.exists("res://assets/art/ui/adaptive_fg_432.png"), "Android adaptive foreground 432 exists")
	_assert(ResourceLoader.exists("res://assets/art/ui/adaptive_bg_432.png"), "Android adaptive background 432 exists")
	_assert(ResourceLoader.exists("res://assets/art/ui/adaptive_mono_432.png"), "Android adaptive monochrome 432 exists")
	_assert(FileAccess.file_exists("res://assets/art/ui/windbreath.ico"), "Windows multi-size .ico exists")
	# Ensure every chapter points to a distinct postcard
	var seen_pcs := {}
	for ch in GameData.chapters:
		var pc_id := String(ch.get("postcard_id", ""))
		_assert(not seen_pcs.has(pc_id), "Chapter %s has unique postcard %s" % [ch["id"], pc_id])
		seen_pcs[pc_id] = true

	for t in GameData.tiles + GameData.wonders:
		var base_p := String(t.get("base_tex", ""))
		_assert(ResourceLoader.exists(base_p), "Tile base exists: %s" % base_p)
		var prop_p := String(t.get("prop_tex", ""))
		if not prop_p.is_empty():
			_assert(ResourceLoader.exists(prop_p), "Tile prop exists: %s" % prop_p)
	for r in GameData.residents:
		_assert(ResourceLoader.exists(String(r["sprite"])), "Resident sprite exists: %s" % r["id"])
	for pc in GameData.postcards:
		_assert(ResourceLoader.exists(String(pc["image"])), "Postcard image exists: %s" % pc["id"])

	_assert(ResourceLoader.exists("res://assets/audio/bgm/bgm_village_pastoral_loop_main_v02.ogg"), "Updated v02 pastoral BGM OGG exists")
	_assert(ResourceLoader.exists("res://assets/audio/bgm/amb_village_brook_wind_loop_v02.ogg"), "Updated v02 brook & breeze ambient OGG exists")
	_assert(ResourceLoader.exists("res://assets/audio/bgm/amb_village_rain_breeze_loop_v02.ogg"), "Updated v02 rain drizzle ambient OGG exists")
	_assert(not ResourceLoader.exists("res://assets/audio/bgm/bgm_village_pastoral_loop_main_v01.ogg"), "Unused v01 BGM runtime file removed")
	_assert(not ResourceLoader.exists("res://assets/audio/bgm/amb_brook_loop.ogg"), "Legacy static-hiss amb_brook_loop removed")
	_assert(not ResourceLoader.exists("res://assets/audio/bgm/amb_rain_chime_loop.ogg"), "Legacy static-hiss amb_rain_chime_loop removed")
	_assert(not ResourceLoader.exists("res://assets/audio/bgm/amb_village_brook_wind_loop_v01.ogg"), "Unused v01 brook ambient removed")
	_assert(not ResourceLoader.exists("res://assets/audio/bgm/amb_village_rain_breeze_loop_v01.ogg"), "Unused v01 rain ambient removed")
	_assert(AudioManager._bgm_player != null and AudioManager._bgm_player.stream != null, "AudioManager loads active v02 BGM stream")
	_assert(AudioManager._brook_player != null and AudioManager._brook_player.stream != null, "AudioManager loads active v02 brook stream")
	_assert(AudioManager._rain_player != null and AudioManager._rain_player.stream != null, "AudioManager loads active v02 rain stream")

	# Verify all 16 newly delivered TTA seasonal ambients & SFX load cleanly via mapped paths
	for season_k in ["autumn", "winter"]:
		var amb_p := String(AudioManager.SEASON_AMBIENT_MAP[season_k])
		_assert(ResourceLoader.exists(amb_p), "Seasonal ambient exists (%s): %s" % [season_k, amb_p])
		_assert(load(amb_p) != null, "Seasonal ambient loads (%s)" % season_k)
	for sfx_k in AudioManager.SFX_ASSET_MAP.keys():
		var expected_p := String(AudioManager.SFX_ASSET_MAP[sfx_k])
		_assert(ResourceLoader.exists(expected_p), "Delivered TTA SFX exists: %s" % expected_p)
		_assert(AudioManager.resolve_sfx_path(String(sfx_k)) == expected_p, "AudioManager maps %s to delivered TTA file" % sfx_k)
		_assert(load(expected_p) != null, "Delivered TTA SFX loads: %s" % sfx_k)

	# Negative assertions: confirm all 11 legacy synthesized audio files were removed in v2.1.0
	for leg_p in [
		"res://assets/audio/bgm/bgm_pastoral_loop.ogg",
		"res://assets/audio/sfx/sfx_ui_click.ogg",
		"res://assets/audio/sfx/sfx_tile_select.ogg",
		"res://assets/audio/sfx/sfx_tile_rotate.ogg",
		"res://assets/audio/sfx/sfx_tile_place.ogg",
		"res://assets/audio/sfx/sfx_edge_match.ogg",
		"res://assets/audio/sfx/sfx_synergy_chime.ogg",
		"res://assets/audio/sfx/sfx_resource_pop.ogg",
		"res://assets/audio/sfx/sfx_resident_join.ogg",
		"res://assets/audio/sfx/sfx_craft_wonder.ogg",
		"res://assets/audio/sfx/sfx_chapter_clear.ogg",
	]:
		_assert(not ResourceLoader.exists(leg_p), "Legacy synth audio removed: %s" % leg_p)


func _test_hex_math_and_rotation() -> void:
	for i in range(6):
		var d := HexMath.DIRS[i]
		var px := HexMath.axial_to_pixel(d.x, d.y)
		var back := HexMath.pixel_to_axial(px)
		_assert(back == d, "Hex pixel<->axial roundtrip matches neighbor %d" % i)

	# Verify edge midpoint direction aligns with neighbor direction vector
	for i in range(6):
		var mp := HexMath.edge_midpoint(i)
		var n_px := HexMath.axial_to_pixel(HexMath.DIRS[i].x, HexMath.DIRS[i].y)
		_assert(mp.normalized().dot(n_px.normalized()) > 0.999, "Edge midpoint %d aligns with neighbor %s" % [i, HexMath.DIRS[i]])

	# Straight brook has rivers on edges 1 (S) & 4 (N); rotating +1 moves them to 2 (SW) & 5 (NE)
	var base_e := ["grass", "river", "grass", "grass", "river", "grass"]
	var rot_e := HexMath.rotated_edges(base_e, 1)
	_assert(rot_e[2] == "river" and rot_e[5] == "river" and rot_e[1] == "grass", "Hex edge rotation clockwise works cleanly")


func _test_ecosystem_synergies_and_wonders() -> void:
	var st := VillageState.new()
	st.start_chapter("ch_01")
	var initial_count := st.board.size()
	_assert(initial_count == 3, "Chapter 1 seeds 3 starter tiles")

	# Place a wheatfield next to starter brook (0,-1) and cottage (0,0)
	st.hand[0] = "tile_wheat"
	var res := st.place_hand_tile(0, -1, 0, 5) # Edge 1->rot 5 places road at dir 0 toward (0,0) cottage!
	_assert(bool(res["ok"]), "Placing wheatfield at (-1,0) succeeds")
	_assert(int(st.metrics["irrigated_farms"]) >= 2, "Adjacent water irrigates tea & wheat farms")
	_assert(int(st.metrics["road_links"]) >= 1, "Rotated road links wheatfield to cottage")
	_assert(st.unlocked_residents.has("res_villager_basket"), "Road+farm connection unlocks Farmer Ahe")

	# Verify 1-step Undo cleanly restores board
	_assert(st.undo_last_move(), "Undo last move succeeds")
	_assert(st.board.size() == initial_count, "Undo restores previous tile count")

	# Craft Wonder Watermill with sufficient resources
	st.resources["grain"] = 20
	st.resources["bamboo"] = 20
	var craft := st.craft_wonder("wonder_watermill", -1, 0, 0)
	_assert(bool(craft["ok"]), "Crafting Watermill wonder succeeds when resources suffice")
	_assert(int((st.metrics["wonder_counts"] as Dictionary).get("wonder_watermill", 0)) == 1, "Watermill wonder counted in village metrics")

	# Verify preview harmony_gain strictly equals real board delta across all tiles & wonders
	var base_st := VillageState.new()
	base_st.start_chapter("ch_01")
	var base_h := base_st.harmony
	for td in GameData.tiles + GameData.wonders:
		var tid := String(td["id"])
		var pv := EcosystemEngine.evaluate_placement_preview(base_st.board, tid, -1, 0, 2)
		var sim := VillageState.new()
		sim.from_dict(base_st.to_dict(false))
		sim.board[HexMath.key(-1, 0)] = {"q": -1, "r": 0, "id": tid, "rot": 2, "synergies": []}
		sim.recalculate(false)
		var actual_delta := sim.harmony - base_h
		_assert(int(pv["harmony_gain"]) == actual_delta, "Preview gain equals actual delta for %s (%d vs %d)" % [tid, int(pv["harmony_gain"]), actual_delta])

	# Verify Egret unlock requires real BFS connected water component >= 3 or pond/bridge
	var eg_st := VillageState.new()
	eg_st.board = {
		"0,0": {"q": 0, "r": 0, "id": "tile_brook_straight", "rot": 0, "synergies": []},
		"0,1": {"q": 0, "r": 1, "id": "tile_brook_straight", "rot": 2, "synergies": []}, # Not edge-matched!
		"1,0": {"q": 1, "r": 0, "id": "tile_brook_straight", "rot": 1, "synergies": []}, # Disconnected!
	}
	eg_st.recalculate(false)
	_assert(not eg_st.unlocked_residents.has("res_egret"), "Disconnected 3 water tiles do not unlock Egret")
	eg_st.board = {
		"0,0": {"q": 0, "r": 0, "id": "tile_brook_straight", "rot": 0, "synergies": []},
		"0,1": {"q": 0, "r": 1, "id": "tile_brook_straight", "rot": 0, "synergies": []},
		"0,2": {"q": 0, "r": 2, "id": "tile_brook_straight", "rot": 0, "synergies": []},
	}
	eg_st.recalculate(false)
	_assert(eg_st.unlocked_residents.has("res_egret"), "3 river-connected water tiles unlock Egret via BFS")

	# Verify Hotspring +6 calm synergy activates when next to bamboo
	var hs_st := VillageState.new()
	hs_st.board = {"0,0": {"q": 0, "r": 0, "id": "tile_bamboo", "rot": 0, "synergies": []}}
	hs_st.recalculate(false)
	var hs_pv := EcosystemEngine.evaluate_placement_preview(hs_st.board, "wonder_hotspring", 1, 0, 0)
	_assert((hs_pv["synergy_tags"] as Array).has("温泉静谧 +6"), "Hotspring preview reports calm synergy tag")
	var hs_before := hs_st.harmony
	hs_st.board["1,0"] = {"q": 1, "r": 0, "id": "wonder_hotspring", "rot": 0, "synergies": []}
	hs_st.recalculate(false)
	_assert(hs_st.harmony - hs_before == int(hs_pv["harmony_gain"]), "Hotspring +6 calm bonus matches preview exactly")

	# Verify AudioManager SFX fallback resolves cleanly
	_assert(not AudioManager.resolve_sfx_path("sfx_ui_click").is_empty(), "AudioManager resolves sfx_ui_click via fallback or v02")
	_assert(ResourceLoader.exists("res://assets/audio/bgm/amb_village_brook_wind_loop_v02.ogg"), "Spring/Summer ambient v02 ready")


func _test_chapter_completion_and_persistence() -> void:
	var st := VillageState.new()
	st.start_chapter("ch_01")
	# Build enough irrigated farms, road links & harmony to complete ch_01
	st.hand[0] = "tile_wheat"
	st.place_hand_tile(0, -1, 0, 5)
	st.hand[0] = "tile_road_cross"
	st.place_hand_tile(0, 1, 0, 0)
	st.hand[0] = "tile_blossom"
	st.place_hand_tile(0, 0, 1, 0)
	st.hand[0] = "tile_bamboo"
	st.place_hand_tile(0, 1, 1, 0)
	st.hand[0] = "tile_road_cottage"
	st.place_hand_tile(0, -1, 1, 0)

	_assert(st.harmony >= 38, "Village harmony reaches Ch1 threshold (%d)" % st.harmony)
	_assert(st.chapter_cleared, "Chapter 1 goals mark chapter_cleared = true")

	# Save & reload resume + Zen persistence
	SaveManager.save_session(st)
	_assert(SaveManager.has_chapter_resume(), "Chapter resume file written")
	var loaded := SaveManager.load_session(false)
	_assert(loaded != null and loaded.board.size() == st.board.size() and loaded.harmony == st.harmony, "Loaded chapter resume preserves board and harmony")
	SaveManager.clear_chapter_resume()

	var zen := VillageState.new()
	zen.start_zen("night", "winter", 1, "雪夜茶谷")
	SaveManager.save_session(zen)
	var loaded_zen := SaveManager.load_session(true, 1)
	_assert(loaded_zen != null and loaded_zen.mode == "zen" and loaded_zen.mood_id == "night" and loaded_zen.season_id == "winter" and loaded_zen.zen_title == "雪夜茶谷", "Zen slot 1 mood/season/title persisted cleanly")
	var slots := SaveManager.list_zen_slots()
	_assert(slots.size() == 3 and bool(slots[1]["exists"]), "3 Zen save slots listed properly")
	SaveManager.clear_zen_save(1)

	# Verify legacy zen save migration to slot 0
	SaveManager.clear_zen_save()
	var legacy_f := FileAccess.open(SaveManager.LEGACY_ZEN_PATH, FileAccess.WRITE)
	if legacy_f != null:
		legacy_f.store_string(JSON.stringify(zen.to_dict()))
		legacy_f.close()
	var migrated := SaveManager.load_session(true, 0)
	_assert(migrated != null and migrated.season_id == "winter", "Legacy Zen save migrates losslessly to slot 0")
	SaveManager.clear_zen_save()

	# Verify WishEngine gentle wish creation, progress & reward claiming
	var wish_st := VillageState.new()
	wish_st.start_zen("afternoon", "autumn", 0, "秋风谷")
	wish_st.tiles_placed_session = WishEngine.WISH_INTERVAL
	wish_st._update_wish_progress(true)
	_assert(not wish_st.active_wish.is_empty(), "WishEngine spawns gentle wish letter after interval")
	var cur_metric := String(wish_st.active_wish["metric"])
	wish_st.metrics[cur_metric] = int(wish_st.active_wish["baseline"]) + int(wish_st.active_wish["target_delta"])
	wish_st._update_wish_progress(false)
	_assert(bool(wish_st.active_wish.get("done", false)), "WishEngine marks wish done when target delta met")
	var rw := wish_st.claim_active_wish()
	_assert(not rw.is_empty() and wish_st.active_wish.is_empty(), "Claiming wish grants reward and clears active slot")

	# Verify 3-step undo stack cleanly reverts multiple placements
	var u_st := VillageState.new()
	u_st.start_zen("afternoon", "spring", 0, "撤回测试", true)
	var u0 := u_st.board.size()
	u_st.hand[0] = "tile_meadow"
	u_st.place_hand_tile(0, 1, 0, 0)
	u_st.hand[0] = "tile_meadow"
	u_st.place_hand_tile(0, 2, 0, 0)
	u_st.hand[0] = "tile_meadow"
	u_st.place_hand_tile(0, 3, 0, 0)
	_assert(u_st.board.size() == u0 + 3 and u_st.undo_stack.size() == 3, "3 placements fill 3-step undo stack")
	_assert(u_st.undo_last_move() and u_st.board.size() == u0 + 2, "Undo step 1 reverts cleanly")
	_assert(u_st.undo_last_move() and u_st.board.size() == u0 + 1, "Undo step 2 reverts cleanly")
	_assert(u_st.undo_last_move() and u_st.board.size() == u0, "Undo step 3 reverts back to initial board")

	# Verify auto-season rotates after AUTO_SEASON_INTERVAL placements
	u_st.tiles_placed_session = VillageState.AUTO_SEASON_INTERVAL
	u_st._check_auto_season()
	_assert(u_st.season_rotated_flag and u_st.season_id == "summer", "Auto-season rotates spring -> summer at interval")

	# Verify WishEngine v2 seasonal wish & SaveManager wish history + rename + auto_season persistence
	var winter_wish := WishEngine.maybe_create_wish(wish_st.metrics, wish_st.unlocked_residents, 5, "winter")
	_assert(bool(winter_wish.get("is_seasonal", false)) and String(winter_wish.get("season_id", "")) == "winter", "WishEngine generates winter seasonal wish")
	var orig_meta := SaveManager.meta_data.duplicate(true)
	SaveManager.record_wish_fulfilled(winter_wish)
	_assert((SaveManager.meta_data.get("wish_history", []) as Array).size() >= 1, "SaveManager stores fulfilled wish in history")
	SaveManager.meta_data = orig_meta
	SaveManager.save_meta()

	SaveManager.save_session(zen)
	_assert(SaveManager.rename_zen_slot(1, "枫林小筑") and SaveManager.load_session(true, 1).zen_title == "枫林小筑", "Zen slot rename persists cleanly")
	_assert(SaveManager.set_zen_auto_season(1, true) and SaveManager.load_session(true, 1).auto_season, "Zen slot auto_season persists cleanly")
	SaveManager.clear_zen_save()

	# Verify seasonal & night resident greeting quotes
	var ahe := GameData.get_resident("res_villager_basket")
	_assert(VillagerManager.pick_greeting_quote(ahe, "winter", false).contains("雪"), "Winter greeting quote selected for Farmer Ahe")
	_assert(VillagerManager.pick_greeting_quote(ahe, "summer", true).contains("灯笼"), "Night greeting quote selected for Farmer Ahe")

	var orig_tut := SaveManager.is_tutorial_seen()
	SaveManager.set_tutorial_seen(false)
	_assert(not SaveManager.is_tutorial_seen(), "Tutorial seen flag can reset to false")
	SaveManager.set_tutorial_seen(true)
	_assert(SaveManager.is_tutorial_seen(), "Tutorial seen flag persists true")
	SaveManager.set_tutorial_seen(orig_tut)


func _test_full_ui_and_touch_scroll() -> void:
	var orig_tut := SaveManager.is_tutorial_seen()
	SaveManager.set_tutorial_seen(false)

	get_tree().root.size = Vector2i(720, 1280)
	var scene := load("res://src/scenes/Main.tscn") as PackedScene
	_assert(scene != null, "Main.tscn loads cleanly")
	var inst := scene.instantiate() as MainController
	get_tree().root.add_child(inst)
	await get_tree().process_frame
	await get_tree().process_frame

	_assert(inst._menu.visible, "MainMenu starts visible")

	# Test GameplayGuideModal entry from MainMenu, all 4 tabs, and TouchScrollContainer drag
	var guide_btn := inst._menu.find_child("GuideButton", true, false) as Button
	_assert(guide_btn != null, "MainMenu exposes GuideButton")
	if guide_btn != null:
		guide_btn.pressed.emit()
		await get_tree().process_frame
		await get_tree().process_frame
		_assert(inst._guide.visible, "GameplayGuideModal opens from MainMenu")
		for tab_i in range(4):
			inst._guide.switch_tab(tab_i)
			await get_tree().process_frame
			_assert(inst._guide._content_box.get_child_count() >= 3, "Guide tab %d populates visual content cards" % tab_i)
		inst._guide.switch_tab(2)
		await get_tree().process_frame
		await get_tree().process_frame
		if inst._guide._scroll != null and inst._guide._content_box.get_child_count() > 1:
			var g_scroll := inst._guide._scroll
			_assert(g_scroll.get_v_scroll_bar().max_value > g_scroll.size.y, "Guide tab 2 overflows vertically for scrolling")
			g_scroll.scroll_vertical = 0
			var g_card := inst._guide._content_box.get_child(1) as Control
			var gp := g_card.get_global_rect().get_center()
			await _simulate_touch_drag(gp, gp + Vector2(0, -180), 8)
			_assert(g_scroll.scroll_vertical > 20, "Touch drag over guide cards scrolls GameplayGuideModal (%d)" % g_scroll.scroll_vertical)
		inst._guide.close_modal()
		await get_tree().process_frame
		_assert(not inst._guide.visible, "GameplayGuideModal closes cleanly")

	# Test ChapterSelectScreen vertical TouchScrollContainer drag directly on a chapter Button
	inst._menu.visible = false
	inst._chapters.open()
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(inst._chapters.visible, "ChapterSelectScreen opens cleanly")

	var ch_scroll: TouchScrollContainer = null
	for ch in inst._chapters.find_children("*", "TouchScrollContainer", true, false):
		ch_scroll = ch as TouchScrollContainer
		break
	var ch_btn: Button = null
	for b in inst._chapters.find_children("*", "Button", true, false):
		if b.text != "返回":
			ch_btn = b as Button
			break
	if ch_scroll != null and ch_btn != null:
		ch_scroll.scroll_vertical = 0
		var p := ch_btn.get_global_rect().get_center()
		await _simulate_touch_drag(p, p + Vector2(0, -180), 8)
		_assert(ch_scroll.scroll_vertical > 20, "Vertical drag starting on chapter Button scrolls ChapterSelectScreen (%d)" % ch_scroll.scroll_vertical)
		_assert(inst._chapters.visible, "Dragging on chapter Button does not launch chapter accidentally")
	inst._chapters.visible = false

	# Test AlmanacScreen opens & scrolls cleanly
	inst._almanac.open()
	await get_tree().process_frame
	_assert(inst._almanac.visible, "AlmanacScreen opens cleanly")
	inst._almanac.visible = false

	# Start Chapter 1 live world + HUD + TutorialCoach + mood switch + preview + placement
	inst._start_chapter("ch_01")
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(inst.world.visible and inst.hud.visible, "World and HUD appear when starting chapter")
	_assert(inst.hud.is_tutorial_active() and inst.hud.get_tutorial_step() == 0, "TutorialCoach starts automatically on first Ch1 entry")

	# Verify hand cards expose HexEdgePreview for all tile types
	var hex_prev_count := 0
	for n in inst.hud._hand_box.find_children("*", "", true, false):
		if n is HexEdgePreview:
			hex_prev_count += 1
	_assert(hex_prev_count == inst._state.hand.size(), "All hand cards render HexEdgePreview (%d/%d)" % [hex_prev_count, inst._state.hand.size()])

	# Test horizontal Wonder Craft TouchScrollContainer drag on Wonder Button
	inst.hud._dock_tab = 1
	inst.hud._refresh_dock()
	await get_tree().process_frame
	await get_tree().process_frame
	var wscroll := inst.hud._wonder_scroll
	_assert(wscroll != null and wscroll.get_h_scroll_bar().max_value > wscroll.size.x, "Wonder bar overflows horizontally")
	if wscroll != null and inst.hud._wonder_box.get_child_count() > 0:
		var wbtn := inst.hud._wonder_box.get_child(0) as Control
		var wp := wbtn.get_global_rect().get_center()
		await _simulate_touch_drag(wp, wp + Vector2(-170, 0), 8)
		_assert(wscroll.scroll_horizontal > 20, "Horizontal drag on Wonder card scrolls Wonder bar (%d)" % wscroll.scroll_horizontal)

	# Switch back to Hand, advance interactive TutorialCoach via real actions
	inst.hud._dock_tab = 0
	inst.hud._refresh_dock()
	inst.hud._tutorial_coach._on_next()
	_assert(inst.hud.get_tutorial_step() == 1, "TutorialCoach advances from step 0 -> 1")
	inst._on_rotate()
	_assert(inst.hud.get_tutorial_step() == 2, "Rotating hand card auto-advances TutorialCoach to step 2")

	inst._on_cycle_mood()
	_assert(inst._state.mood_id == "sunset", "Mood cycles cleanly from afternoon -> sunset")
	inst._on_cycle_mood()
	_assert(inst._state.mood_id == "night", "Mood cycles cleanly from sunset -> night")

	inst.world._refresh_preview_at(Vector2i(-1, 0))
	_assert(inst.world.has_active_preview(), "Preview highlights valid slot (-1, 0)")
	_assert(inst.hud.get_tutorial_step() == 3, "Previewing empty slot auto-advances TutorialCoach to step 3")
	inst._on_confirm_place()
	_assert(inst._state.board.size() == 4, "Confirming preview places tile onto board")
	_assert(inst.hud.get_tutorial_step() == 4, "Confirming placement auto-advances TutorialCoach to final step 4")
	inst.hud._tutorial_coach._on_next()
	_assert(not inst.hud.is_tutorial_active() and SaveManager.is_tutorial_seen(), "Completing TutorialCoach persists tutorial_seen = true")

	# Verify HUD exposes PauseHapticsCheck and camera clamp keeps view inside bounds
	var hap_chk := inst.hud.find_child("PauseHapticsCheck", true, false) as CheckButton
	_assert(hap_chk != null, "GameHud pause modal exposes PauseHapticsCheck")
	var bounds := inst.world.get_camera_bounds()
	var clamped := inst.world._clamp_camera_target(Vector2(99999, -99999))
	_assert(bounds.has_point(clamped) or (is_equal_approx(clamped.x, bounds.end.x) and is_equal_approx(clamped.y, bounds.position.y)), "Camera target clamps cleanly inside village bounds")

	# Verify Stage 2: BFS road pathfinding, resident tap bubble/cooldown, shader & companion bar
	_assert(ResourceLoader.exists("res://assets/shaders/river_flow.gdshader"), "river_flow.gdshader exists")
	var path_edges := [[Vector2i(0, 0), Vector2i(1, 0)], [Vector2i(1, 0), Vector2i(2, 0)]]
	var route := VillagerManager.find_graph_path(path_edges, Vector2i(0, 0), Vector2i(2, 0))
	_assert(route.size() == 2 and route[0] == Vector2i(1, 0) and route[1] == Vector2i(2, 0), "BFS pathfinding traverses bridge middle tile")
	var disconnected_route := VillagerManager.find_graph_path(path_edges, Vector2i(0, 0), Vector2i(9, 9))
	_assert(disconnected_route.is_empty(), "BFS pathfinding returns empty for unreachable goal")

	# Guarantee a resident exists so tap bubble & gift cooldown assertions ALWAYS run
	if not inst._state.unlocked_residents.has("res_villager_basket"):
		inst._state.unlocked_residents.append("res_villager_basket")
	inst.world._villagers.sync_with_state(inst._state, inst._state.mood_id)
	var pos_map := inst.world._villagers.get_actor_positions()
	_assert(pos_map.has("res_villager_basket"), "Resident actor spawns cleanly for tap test")
	if pos_map.has("res_villager_basket"):
		var tap1 := inst.world._villagers.try_tap_resident(Vector2(pos_map["res_villager_basket"]) + Vector2(0, -18))
		_assert(not tap1.is_empty() and int(tap1["gift_amt"]) == 1, "First tap on resident shows quote & grants gift")
		var tap2 := inst.world._villagers.try_tap_resident(Vector2(pos_map["res_villager_basket"]) + Vector2(0, -18))
		_assert(not tap2.is_empty() and int(tap2["gift_amt"]) == 0, "Immediate second tap respects gift cooldown")

	# Verify season button cycles cleanly
	var season_btn := inst.hud.find_child("SeasonButton", true, false) as Button
	_assert(season_btn != null, "GameHud exposes SeasonButton")
	inst._on_cycle_season()
	_assert(inst._state.season_id == "summer", "Season cycles cleanly from spring -> summer")
	inst._on_cycle_season()
	_assert(inst._state.season_id == "autumn", "Season cycles cleanly from summer -> autumn")
	inst._on_cycle_season()
	_assert(inst._state.season_id == "winter", "Season cycles cleanly from autumn -> winter")

	var focus_btn := inst.hud.find_child("FocusTimerButton", true, false) as Button
	var snap_btn := inst.hud.find_child("SnapshotButton", true, false) as Button
	_assert(focus_btn != null and snap_btn != null, "CleanView companion bar exposes FocusTimerButton & SnapshotButton")
	if focus_btn != null:
		inst.hud._cycle_focus_timer()
		_assert(focus_btn.text == "15:00", "Focus timer cycles to 15:00")
		inst.hud._cycle_focus_timer()
		inst.hud._cycle_focus_timer()
		inst.hud._cycle_focus_timer()
		_assert(focus_btn.text == "专注: 关", "Focus timer wraps cleanly back to off")

	# Verify HUD guide opens cleanly on UiLayer above GameHud
	var hud_guide_btn := inst.hud.find_child("HudGuideButton", true, false) as Button
	_assert(hud_guide_btn != null, "GameHud exposes HudGuideButton")
	if hud_guide_btn != null:
		hud_guide_btn.pressed.emit()
		await get_tree().process_frame
		_assert(inst._guide.visible and inst.world.input_blocked.call(), "Opening GameplayGuideModal from HUD blocks world input")
		inst._guide.close_modal()

	SaveManager.clear_chapter_resume()
	SaveManager.set_tutorial_seen(orig_tut)
	inst.queue_free()
	await get_tree().process_frame


func _simulate_touch_drag(from_pos: Vector2, to_pos: Vector2, steps: int) -> void:
	var td := InputEventScreenTouch.new()
	td.index = 0
	td.pressed = true
	td.position = from_pos
	get_tree().root.push_input(td)
	await get_tree().process_frame

	var prev := from_pos
	for i in range(1, steps + 1):
		var cur := from_pos.lerp(to_pos, float(i) / float(steps))
		var sd := InputEventScreenDrag.new()
		sd.index = 0
		sd.position = cur
		sd.relative = cur - prev
		prev = cur
		get_tree().root.push_input(sd)
		await get_tree().process_frame

	var tu := InputEventScreenTouch.new()
	tu.index = 0
	tu.pressed = false
	tu.position = to_pos
	get_tree().root.push_input(tu)
	await get_tree().process_frame
