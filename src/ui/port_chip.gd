class_name PortChip
extends Button
## A tag on one side of a machine while its ports are being set: "In" on
## teal, "Out" on orange, or a dashed "Off", with the side's name after it.
## On a machine that makes several fluids, an Out chip names the fluid it
## sends ("Water") after a dot of its colour. An item hatch's chip starts
## with a small square, like the hatch, and names what it moves ("Items In").
## Tapping it moves the side on to its next setting.

const HEIGHT := 30.0
const PAD := 12.0
const GAP := 5.0
const DOT := 12.0
const ROLE_SIZE := 14
const SIDE_SIZE := 12

## The machine's cell this side belongs to, and the side's direction.
var cell: Vector3i
var face: Vector3i
## What the side's port moves, said before In and Out ("Items"); empty for fluid.
var kind := ""
var role := Ports.Role.OFF
## What the chip says the side is set to: "Off", "In", "Out", "Water"...
var label := "Off"
## The colour of the fluid an Out sends on a machine that makes several;
## transparent for none.
var dot := Color.TRANSPARENT
var side := "":
	set(value):
		if side != value:
			side = value
			_resize()

var _fill := StyleBoxFlat.new()


func _init(port_cell: Vector3i, port_face: Vector3i, kind_label := "") -> void:
	cell = port_cell
	face = port_face
	kind = kind_label
	name = "Port%d%d%d" % [face.x + 1, face.y + 1, face.z + 1]
	flat = true
	focus_mode = Control.FOCUS_NONE
	_fill.set_corner_radius_all(int(HEIGHT))
	_fill.border_color = Palette.PAPER
	_fill.set_border_width_all(3)
	_fill.shadow_color = Color(Palette.INK, 0.16)
	_fill.shadow_size = 6
	_fill.shadow_offset = Vector2(0, 3)
	_fill.anti_aliasing_size = 1.0
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)


func show_setting(setting_role: Ports.Role, setting_label: String, fluid_color: Color) -> void:
	role = setting_role
	label = setting_label if kind == "" or setting_role == Ports.Role.OFF else kind + " " + setting_label
	dot = fluid_color
	_resize()


static func role_color(of: Ports.Role) -> Color:
	return [Palette.CREAM, Palette.PORT_IN, Palette.PORT_OUT][of]


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	var lift := 0.08 if is_hovered() else 0.0
	if role == Ports.Role.OFF:
		var inner := rect.grow(-1.5)
		_draw_pill(inner, Palette.CREAM.lightened(lift))
		_draw_dashed_pill(inner, Palette.INK_MUTED, 3.0)
	else:
		_fill.bg_color = role_color(role).lightened(lift)
		draw_style_box(_fill, rect)
	var ink := Palette.INK_MUTED if role == Ports.Role.OFF else Palette.INK
	var role_font := GameTheme.font(800)
	var side_font := GameTheme.font(700)
	var x := PAD
	if dot.a > 0.0:
		var center := Vector2(x + DOT * 0.5 - 3.0, HEIGHT * 0.5)
		draw_circle(center, DOT * 0.5, Palette.PAPER)
		draw_circle(center, DOT * 0.5 - 2.0, dot)
		x += DOT + GAP - 3.0
	elif kind != "":
		var hatch := Rect2(Vector2(x - 2.0, HEIGHT * 0.5 - DOT * 0.5), Vector2(DOT, DOT))
		draw_rect(hatch, Palette.PAPER)
		draw_rect(hatch.grow(-2.0), ink)
		x += DOT + GAP - 3.0
	var role_width := role_font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, ROLE_SIZE).x
	var baseline := HEIGHT * 0.5 + 5.0
	draw_string(role_font, Vector2(x, baseline), label, HORIZONTAL_ALIGNMENT_LEFT, -1, ROLE_SIZE, ink)
	draw_string(side_font, Vector2(x + role_width + GAP, baseline - 0.5), side, HORIZONTAL_ALIGNMENT_LEFT, -1,
			SIDE_SIZE, Color(ink, 0.75))


func _resize() -> void:
	var role_width := GameTheme.font(800).get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, ROLE_SIZE).x
	var side_width := GameTheme.font(700).get_string_size(side, HORIZONTAL_ALIGNMENT_LEFT, -1, SIDE_SIZE).x
	var dot_width := DOT + GAP - 3.0 if dot.a > 0.0 or kind != "" else 0.0
	custom_minimum_size = Vector2(ceilf(PAD * 2.0 + dot_width + role_width + GAP + side_width), HEIGHT)
	size = custom_minimum_size
	queue_redraw()


func _draw_pill(rect: Rect2, color: Color) -> void:
	var r := rect.size.y * 0.5
	draw_rect(Rect2(rect.position + Vector2(r, 0), rect.size - Vector2(r * 2.0, 0)), color)
	draw_circle(rect.position + Vector2(r, r), r, color)
	draw_circle(rect.end - Vector2(r, r), r, color)


## The outline of a pill in dashes of about 6 px.
func _draw_dashed_pill(rect: Rect2, color: Color, width: float) -> void:
	var r := rect.size.y * 0.5 - width * 0.5
	var left := rect.position + Vector2(rect.size.y * 0.5, rect.size.y * 0.5)
	var right := rect.end - Vector2(rect.size.y * 0.5, rect.size.y * 0.5)
	draw_dashed_line(Vector2(left.x, left.y - r), Vector2(right.x, right.y - r), color, width, 6.0)
	draw_dashed_line(Vector2(right.x, right.y + r), Vector2(left.x, left.y + r), color, width, 6.0)
	var dashes := maxi(2, int(PI * r / 12.0))
	var step := PI / dashes
	for i in dashes:
		var a := PI * 0.5 + i * step
		draw_arc(left, r, a, a + step * 0.5, 4, color, width, true)
		draw_arc(right, r, a + PI, a + PI + step * 0.5, 4, color, width, true)
