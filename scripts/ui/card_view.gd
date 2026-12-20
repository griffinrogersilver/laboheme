extends Control
## Day 106: one playing card of Le Jeu des Bohèmes, drawn in code. Number cards show their
## rank and suit signs; face cards and jokers show the artist's pixel portrait and name.
## Face down shows the back (the Café des Heures Perdues clock).

const CardGame = preload("res://scripts/systems/card_game.gd")
const UiKit = preload("res://scripts/ui/ui_kit.gd")

const SIZE := Vector2(62, 88)
const PAPER := Color(0.95, 0.92, 0.84)
const BACK := Color(0.16, 0.2, 0.36)
const INK := Color(0.12, 0.1, 0.1)
## 7×7 suit signs, one per art.
const SIGNS := {
	"painting": ["......#", ".....##", "....##.", "...##..", ".###...", "####...", ".##...."],   # a brush
	"poetry": ["......#", ".....#.", "....##.", "...##..", "..##...", ".#.....", "#......"],     # a quill
	"music": ["...####", "...#..#", "...#..#", "...#..#", ".###.##", "####.##", ".##...."],      # a note
	"letters": ["###.###", "#.#.#.#", "#.#.#.#", "#.#.#.#", "#.#.#.#", "###.###", "...#..."],     # a book
	"joker": ["...#...", "..###..", "#######", ".#####.", "..#.#..", ".#...#.", "#.....#"],      # a star
}

var card: Dictionary = {}
var face_up := false


func _init() -> void:
	custom_minimum_size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_card(c: Dictionary, up: bool) -> void:
	card = c
	face_up = up
	for ch in get_children():
		ch.queue_free()
	if up and not CardGame.person(c).is_empty():
		var p: Dictionary = CardGame.person(c)
		var portrait := TextureRect.new()
		portrait.texture = Pixel.character_frames(p.get("look", {}))[0]
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		portrait.position = Vector2(13, 16)
		portrait.size = Vector2(36, 40)
		add_child(portrait)
		var full := String(p.get("name", ""))
		var short := full if full.length() <= 12 else full.split(" ")[-1]   # "Monet", "Piaf"
		var name_l := UiKit.label(short, 6, INK)
		name_l.position = Vector2(3, 70)
		name_l.size = Vector2(SIZE.x - 6, 10)
		name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_l.clip_text = true
		add_child(name_l)
	queue_redraw()


func _sign_key() -> String:
	return "joker" if card.has("joker") else String(card.get("suit", "painting"))


func _color() -> Color:
	if card.has("joker"):
		return Color(0.55, 0.3, 0.6)
	return Color(CardGame.suit(card.get("suit", "")).get("color", "#333333"))


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, SIZE)
	if not face_up:
		draw_rect(r, BACK)
		draw_rect(r.grow(-3), BACK.lightened(0.15), false, 1.0)
		var c := SIZE / 2.0
		draw_circle(c, 12.0, Color(0.9, 0.82, 0.55))
		draw_circle(c, 10.0, BACK)
		draw_line(c, c + Vector2(0, -7), Color(0.9, 0.82, 0.55), 1.0)
		draw_line(c, c + Vector2(5, 2), Color(0.9, 0.82, 0.55), 1.0)
		draw_rect(r, INK, false, 1.0)
		return
	var col := _color()
	draw_rect(r, PAPER)
	draw_rect(r.grow(-2), col, false, 1.0)
	draw_rect(r, INK, false, 1.0)
	var rank := "JK" if card.has("joker") else String(CardGame.RANK_NAMES.get(int(card["value"]), str(card["value"])))
	var font := get_theme_default_font()
	draw_string(font, Vector2(4, 12), rank, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, col)
	_sign(Vector2(4, 15), col, 1)
	_sign(Vector2(SIZE.x - 11, SIZE.y - 11), col, 1)
	if CardGame.person(card).is_empty():
		# number card: big sign in the middle and the rank
		_sign(SIZE / 2.0 - Vector2(10.5, 10.5), col, 3)
		draw_string(font, Vector2(0, SIZE.y - 14), str(card["value"]), HORIZONTAL_ALIGNMENT_CENTER, SIZE.x, 12, col)


func _sign(at: Vector2, col: Color, px: int) -> void:
	var rows: Array = SIGNS.get(_sign_key(), SIGNS["joker"])
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			if row[x] == "#":
				draw_rect(Rect2(at + Vector2(x, y) * px, Vector2(px, px)), col)
