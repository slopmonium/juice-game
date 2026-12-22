class_name CoinCounter
extends PanelContainer
## The player's coins, on a small sticker in the corner: a coin and the
## count. The count rolls to a new total and the sticker gives a small nudge
## when coins come in or go out.

@export var coin_icon: Texture2D

var motion: MotionSettings

var _wallet: Wallet
var _label := Label.new()
var _shown := 0.0
var _nudge := 0.0


func _ready() -> void:
	theme_type_variation = GameTheme.STICKER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := TextureRect.new()
	icon.texture = coin_icon
	icon.custom_minimum_size = Vector2(28, 28)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(icon)
	_label.theme_type_variation = GameTheme.STICKER_TITLE
	_label.custom_minimum_size = Vector2(52, 0)
	row.add_child(_label)
	add_child(row)


func bind(wallet: Wallet) -> void:
	_wallet = wallet
	_shown = wallet.coins
	_label.text = str(wallet.coins)
	wallet.changed.connect(func(_delta: int) -> void: _nudge = 1.0)


## The number the sticker shows now (it rolls towards the wallet's).
func get_shown() -> int:
	return roundi(_shown)


func _process(delta: float) -> void:
	if _wallet == null:
		return
	var still := motion != null and motion.reduced
	_shown = float(_wallet.coins) if still or absf(_shown - _wallet.coins) < 0.5 \
			else lerpf(_shown, _wallet.coins, 1.0 - exp(-12.0 * delta))
	_label.text = str(get_shown())
	_nudge = 0.0 if still else maxf(0.0, _nudge - delta * 5.0)
	pivot_offset = size * 0.5
	scale = Vector2.ONE * (1.0 + 0.08 * sin(_nudge * PI))
