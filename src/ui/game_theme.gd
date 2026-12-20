class_name GameTheme
## Builds the interface theme from the style guide: Nunito throughout, ink
## text, cream sticker cards with a white die-cut edge, and the tool tray.

const FONT_PATH := "res://content/fonts/Nunito-Latin.ttf"
## Theme type of the info card.
const STICKER := &"Sticker"
## Theme type of the tool tray.
const TRAY := &"Tray"
## Theme type of a sticker's title.
const STICKER_TITLE := &"StickerTitle"
## Theme type of a short bold note on a sticker (beside its button).
const STICKER_NOTE := &"StickerNote"
## Theme type of the button on a sticker (a menu's Ports / Done).
const STICKER_BUTTON := &"StickerButton"

static var _fonts: Dictionary[int, FontVariation] = {}


## Nunito at [param weight] (200 to 1000; the guide uses 600 to 900).
static func font(weight: int) -> FontVariation:
	if not _fonts.has(weight):
		var variation := FontVariation.new()
		variation.base_font = load(FONT_PATH)
		variation.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
		_fonts[weight] = variation
	return _fonts[weight]


static func build() -> Theme:
	var theme := Theme.new()
	theme.default_font = font(600)
	theme.default_font_size = 15
	theme.set_color(&"font_color", &"Label", Palette.INK)

	theme.set_type_variation(STICKER_TITLE, &"Label")
	theme.set_font(&"font", STICKER_TITLE, font(800))
	theme.set_font_size(&"font_size", STICKER_TITLE, 20)
	theme.set_color(&"font_color", STICKER_TITLE, Palette.INK)

	theme.set_font(&"normal_font", &"RichTextLabel", font(600))
	theme.set_font(&"bold_font", &"RichTextLabel", font(800))
	theme.set_font_size(&"normal_font_size", &"RichTextLabel", 15)
	theme.set_font_size(&"bold_font_size", &"RichTextLabel", 15)
	theme.set_color(&"default_color", &"RichTextLabel", Palette.INK_MUTED)
	theme.set_constant(&"line_separation", &"RichTextLabel", 3)

	theme.set_type_variation(STICKER, &"PanelContainer")
	theme.set_stylebox(&"panel", STICKER, _sticker())
	theme.set_type_variation(STICKER_NOTE, &"Label")
	theme.set_font(&"font", STICKER_NOTE, font(800))
	theme.set_color(&"font_color", STICKER_NOTE, Palette.INK)

	theme.set_type_variation(STICKER_BUTTON, &"Button")
	theme.set_font(&"font", STICKER_BUTTON, font(800))
	theme.set_font_size(&"font_size", STICKER_BUTTON, 15)
	for state in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_focus_color", &"font_hover_pressed_color"]:
		theme.set_color(state, STICKER_BUTTON, Palette.INK)
	theme.set_stylebox(&"normal", STICKER_BUTTON, _key(Palette.YELLOW, 0))
	theme.set_stylebox(&"hover", STICKER_BUTTON, _key(Palette.YELLOW.lightened(0.15), 0))
	theme.set_stylebox(&"pressed", STICKER_BUTTON, _key(Palette.YELLOW, 3))
	theme.set_stylebox(&"focus", STICKER_BUTTON, StyleBoxEmpty.new())
	theme.set_type_variation(TRAY, &"PanelContainer")
	theme.set_stylebox(&"panel", TRAY, _tray())
	return theme


## Cream card, 4 px paper edge, radius-md, shadow-sticker.
static func _sticker() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Palette.CREAM
	box.border_color = Palette.PAPER
	box.set_border_width_all(4)
	box.set_corner_radius_all(14)
	box.shadow_color = Color(Palette.INK, 0.16)
	box.shadow_size = 10
	box.shadow_offset = Vector2(0, 5)
	box.set_content_margin_all(14)
	box.anti_aliasing_size = 1.0
	return box


## Tray-coloured, radius-xl, a hard tray-lip along the bottom, and a soft lift.
static func _tray() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Palette.TRAY
	box.border_color = Palette.TRAY_LIP
	box.border_width_bottom = 5
	box.set_corner_radius_all(28)
	box.shadow_color = Color(Palette.INK, 0.14)
	box.shadow_size = 12
	box.shadow_offset = Vector2(0, 6)
	box.set_content_margin_all(12)
	box.content_margin_bottom = 8
	return box


## A small yellow key with a deep-yellow lip below it; [param pressed] px of
## the lip are pushed down.
static func _key(color: Color, pressed: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = Palette.YELLOW_DEEP
	box.border_width_bottom = 4 - pressed
	box.set_corner_radius_all(12)
	box.content_margin_left = 18
	box.content_margin_right = 18
	box.content_margin_top = 6 + pressed
	box.content_margin_bottom = 6
	box.expand_margin_top = -pressed
	box.anti_aliasing_size = 1.0
	return box
