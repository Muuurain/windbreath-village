class_name WishLetterModal
extends Control
## Cozy parchment letter popup for gentle "Mountain Wish Letters" (山间来信).

signal claim_requested()
signal closed()

var _avatar: TextureRect
var _title_lbl: Label
var _body_lbl: Label
var _progress_lbl: Label
var _reward_lbl: Label
var _claim_btn: Button
var _panel: PanelContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_ui()


func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.08, 0.11, 0.09, 0.56)
	add_child(backdrop)

	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.offset_left = -286
	_panel.offset_right = 286
	_panel.offset_top = -245
	_panel.offset_bottom = 245
	_panel.add_theme_stylebox_override("panel", UiStyles.make_panel_style(Color(0.99, 0.96, 0.89, 0.98), UiStyles.COL_GOLD, 22, 3))
	add_child(_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_panel.add_child(v)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	v.add_child(hdr)

	_avatar = TextureRect.new()
	_avatar.custom_minimum_size = Vector2(64, 64)
	_avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hdr.add_child(_avatar)

	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_lbl.add_theme_font_size_override("font_size", 20)
	_title_lbl.add_theme_color_override("font_color", UiStyles.COL_SAGE)
	hdr.add_child(_title_lbl)

	var scroll := TouchScrollContainer.new()
	scroll.custom_minimum_size.y = 140
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	UiStyles.style_scroll(scroll)
	v.add_child(scroll)

	var sv := VBoxContainer.new()
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv.add_theme_constant_override("separation", 10)
	scroll.add_child(sv)

	_body_lbl = Label.new()
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_lbl.add_theme_font_size_override("font_size", 16)
	_body_lbl.add_theme_color_override("font_color", UiStyles.COL_TEXT)
	sv.add_child(_body_lbl)

	_progress_lbl = Label.new()
	_progress_lbl.add_theme_font_size_override("font_size", 15)
	_progress_lbl.add_theme_color_override("font_color", UiStyles.COL_BROOK)
	sv.add_child(_progress_lbl)

	_reward_lbl = Label.new()
	_reward_lbl.add_theme_font_size_override("font_size", 15)
	_reward_lbl.add_theme_color_override("font_color", UiStyles.COL_GOLD)
	sv.add_child(_reward_lbl)

	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 10)
	v.add_child(bh)

	_claim_btn = Button.new()
	_claim_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_claim_btn.text = "收下谢礼"
	UiStyles.style_button(_claim_btn, UiStyles.COL_SAGE, true, 50.0)
	_claim_btn.pressed.connect(func():
		EventBus.sfx_requested.emit("sfx_synergy_chime", 0.04)
		claim_requested.emit()
		visible = false
	)
	bh.add_child(_claim_btn)

	var later_btn := Button.new()
	later_btn.text = "稍后再办"
	later_btn.custom_minimum_size = Vector2(130, 50)
	UiStyles.style_button(later_btn, UiStyles.COL_WOOD, false, 50.0)
	later_btn.pressed.connect(func():
		EventBus.sfx_requested.emit("sfx_ui_click", 0.0)
		visible = false
		closed.emit()
	)
	bh.add_child(later_btn)


func open_wish(wish: Dictionary) -> void:
	if wish.is_empty():
		return
	var rdef := GameData.get_resident(String(wish.get("resident_id", "")))
	var sp := String(rdef.get("sprite", ""))
	if not sp.is_empty() and ResourceLoader.exists(sp):
		_avatar.texture = load(sp)
	_title_lbl.text = String(wish.get("title", "山间来信"))
	_body_lbl.text = String(wish.get("body", ""))
	var done := bool(wish.get("done", false))
	_progress_lbl.text = "当前进展：%d / %d %s" % [
		int(wish.get("current_delta", 0)),
		int(wish.get("target_delta", 1)),
		"（已达成 ✓）" if done else "（慢慢完成即可）",
	]
	_reward_lbl.text = "回礼心意：" + WishEngine.format_reward_text(wish.get("reward", {}))
	_claim_btn.visible = done
	visible = true
	EventBus.sfx_requested.emit("sfx_letter_open_paper", 0.03)
	UiStyles.animate_pop_in(_panel)
