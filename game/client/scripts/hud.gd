class_name Hud
extends Control
## Interface do jogo: painel da missão, dica do que fazer, o que o jogador carrega e avisos. Só mostra; não decide nada.
## Cores só da Palette (docs/art/direcao-de-arte.md).

const TOAST_SEC := 7.0

var _title: Label
var _pips: HBoxContainer
var _players: Label
var _hint: Label
var _hint_panel: PanelContainer
var _carry: Label
var _carry_panel: PanelContainer
var _toast: Label
var _toast_panel: PanelContainer
var _toast_left := 0.0
var _guide_panel: PanelContainer
var _arrow: Control
var _guide_text: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT) # sem os offsets o Hud fica com tamanho zero e os painéis saem da tela
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var mission := _panel(Control.PRESET_TOP_LEFT, Vector2(20, 16))
	var box := VBoxContainer.new()
	mission.add_child(box)
	_title = _text(box, 26, "amarelo_lenco")
	_pips = HBoxContainer.new()
	_pips.add_theme_constant_override("separation", 8)
	box.add_child(_pips)
	_players = _text(box, 16, "creme")

	_carry_panel = _panel(Control.PRESET_TOP_RIGHT, Vector2(-20, 16))
	_carry_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_carry = _text(_carry_panel, 20, "creme")

	_hint_panel = _panel(Control.PRESET_CENTER_TOP, Vector2(0, 16))
	_hint_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_hint = _text(_hint_panel, 22, "creme")

	_toast_panel = _panel(Control.PRESET_CENTER_BOTTOM, Vector2(0, -36))
	_toast_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_toast_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_toast_panel.custom_minimum_size.x = 620
	_toast = _text(_toast_panel, 22, "creme")
	_toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	set_carrying([])
	set_hint("")
	_toast_panel.visible = false
	_make_guide()


func _process(delta: float) -> void:
	if _toast_left > 0.0:
		_toast_left -= delta
		_toast_panel.modulate.a = clampf(_toast_left, 0.0, 1.0) # some no último segundo
		_toast_panel.visible = _toast_left > 0.0


func set_mission(title: String, done_count: int, total: int, done: bool) -> void:
	_title.text = "%s  ✓" % title if done else title
	for child in _pips.get_children():
		child.queue_free()
	for i in total:
		var pip := Panel.new()
		pip.custom_minimum_size = Vector2(26, 26)
		pip.add_theme_stylebox_override("panel", _box("amarelo_lenco" if i < done_count else "cinza_grafite", 1.0, 7))
		_pips.add_child(pip)


func set_players(count: int) -> void:
	_players.text = "%d jogador%s na partida" % [count, "" if count == 1 else "es"]


func set_hint(text: String) -> void:
	_hint.text = text
	_hint_panel.visible = not text.is_empty()


func set_carrying(names: Array) -> void:
	_carry.text = "Você carrega: %s" % "  ·  ".join(names)
	_carry_panel.visible = not names.is_empty()


## Aviso central que some sozinho.
func toast(text: String) -> void:
	_toast.text = text
	_toast_left = TOAST_SEC
	_toast_panel.visible = true


func _panel(preset: Control.LayoutPreset, offset: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _box("noite", 0.82, 16))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	panel.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE)
	panel.position += offset
	return panel


func _text(parent: Control, size: int, color: String) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Palette.color(color))
	parent.add_child(label)
	return label


func _box(color: String, alpha: float, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(Palette.color(color), alpha)
	box.set_corner_radius_all(radius)
	box.set_border_width_all(2)
	box.border_color = Palette.color("dourado_antigo")
	box.set_content_margin_all(14)
	return box


## Seta de orientação abaixo do painel da missão: aponta para o próximo alvo, em relação à câmera.
func _make_guide() -> void:
	_guide_panel = _panel(Control.PRESET_TOP_LEFT, Vector2(20, 152)) # à esquerda: no centro ela cobria os pedestais
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	_guide_panel.add_child(box)
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(34, 34)
	box.add_child(holder)
	_arrow = Control.new()
	_arrow.size = Vector2(34, 34)
	_arrow.pivot_offset = Vector2(17, 17)
	_arrow.draw.connect(func() -> void:
		_arrow.draw_colored_polygon(PackedVector2Array([Vector2(17, 1), Vector2(32, 31), Vector2(17, 23), Vector2(2, 31)]), Palette.color("amarelo_lenco")))
	holder.add_child(_arrow)
	_guide_text = _text(box, 20, "creme")
	_guide_panel.visible = false


func set_guide(angle: float, text: String) -> void:
	_guide_panel.visible = true
	_arrow.rotation = angle
	_guide_text.text = text


func clear_guide() -> void:
	_guide_panel.visible = false
