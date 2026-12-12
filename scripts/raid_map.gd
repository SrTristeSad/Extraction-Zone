extends Control
## Compact schematic: north is negative Z. No omniscient enemy tracking.
var player_position := Vector3.ZERO
var exits: Array = []
const MAP_HALF := 47.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func refresh(pos: Vector3, points: Array) -> void:
	player_position = pos
	exits = points
	queue_redraw()

func map_point(pos: Vector3) -> Vector2:
	return Vector2(9, 9) + Vector2(pos.x + MAP_HALF, pos.z + MAP_HALF) / (MAP_HALF * 2.0) * (size - Vector2(18, 18))

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.055,0.08,0.09,0.9))
	draw_rect(Rect2(Vector2(9,9), size-Vector2(18,18)), Color("70806c"))
	draw_line(map_point(Vector3(0,0,-44)), map_point(Vector3(0,0,44)), Color("535d64"), 17)
	draw_line(map_point(Vector3(-44,0,0)), map_point(Vector3(44,0,0)), Color("535d64"), 14)
	for sx in [-1,1]:
		for sz in [-1,1]:
			var center := Vector3(float(sx)*20.0,0,float(sz)*19.0)
			var corner := map_point(center-Vector3(12,0,11.5))
			var opposite := map_point(center+Vector3(12,0,11.5))
			draw_rect(Rect2(corner,opposite-corner),Color("a8aa98"))
			draw_rect(Rect2(corner,opposite-corner),Color("c7c9b6"),false,1)
	for point in exits:
		draw_circle(map_point(point),7,Color("52d98c"))
		draw_circle(map_point(point),3,Color("143c2d"))
	draw_circle(map_point(player_position),5,Color.WHITE)
	draw_circle(map_point(player_position),2,Color("267de3"))
	draw_string(ThemeDB.fallback_font, Vector2(size.x*0.5-5,15), "N", HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color.WHITE)
	draw_rect(Rect2(Vector2.ZERO,size),Color("aab8ae"),false,1)
