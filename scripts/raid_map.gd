extends Control
## Compact schematic: north is negative Z. No omniscient enemy tracking.
var player_position := Vector3.ZERO
var exits: Array = []
var events: Array = []
const MAP_HALF := 47.0
var layout: Dictionary = {}

func configure(plan: Dictionary) -> void:
	layout = plan
	queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func refresh(pos: Vector3, points: Array, markers: Array = []) -> void:
	player_position = pos
	exits = points
	events = markers
	queue_redraw()

func map_point(pos: Vector3) -> Vector2:
	return Vector2(9, 9) + Vector2(pos.x + MAP_HALF, pos.z + MAP_HALF) / (MAP_HALF * 2.0) * (size - Vector2(18, 18))

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.055,0.08,0.09,0.9))
	draw_rect(Rect2(Vector2(9,9), size-Vector2(18,18)), Color(str(layout.get("ground","70806c"))))
	if not layout.is_empty():
		var road_x := float(layout.road_x)
		var road_z := float(layout.road_z)
		var scale_2d := (size-Vector2(18,18))/(MAP_HALF*2.0)
		var widths: Array = layout.road_widths
		var road_color := Color(str(layout.road))
		draw_line(map_point(Vector3(road_x,0,-44)),map_point(Vector3(road_x,0,44)),road_color,float(widths[0])*scale_2d.x)
		draw_line(map_point(Vector3(-44,0,road_z)),map_point(Vector3(44,0,road_z)),road_color,float(widths[1])*scale_2d.y)
		for sector in layout.sectors:
			var center: Vector3 = sector.center
			var corner := map_point(center-Vector3(12,0,12))
			var opposite := map_point(center+Vector3(12,0,12))
			draw_rect(Rect2(corner,opposite-corner),Color(str(sector.color)).lightened(0.12))
			draw_rect(Rect2(corner,opposite-corner),Color("c7c9b6"),false,1)
		for entry in layout.props:
			var extent: Vector3 = entry.size
			if extent == Vector3.ZERO:
				continue
			var angle := float(entry.angle)
			var half := Vector3(absf(cos(angle))*extent.x+absf(sin(angle))*extent.z,0,absf(sin(angle))*extent.x+absf(cos(angle))*extent.z)*0.5
			var center: Vector3 = entry.position
			var corner := map_point(center-half)
			var opposite := map_point(center+half)
			draw_rect(Rect2(corner,opposite-corner),Color("41484a"))
		for tree in layout.trees:
			draw_circle(map_point(tree.position),2.0,Color("394e34"))
	for point in exits:
		draw_circle(map_point(point),7,Color("52d98c"))
		draw_circle(map_point(point),3,Color("143c2d"))
	for point in events:
		var center := map_point(point)
		draw_colored_polygon(PackedVector2Array([center+Vector2(0,-6),center+Vector2(6,0),center+Vector2(0,6),center+Vector2(-6,0)]),Color("ffd061"))
	draw_circle(map_point(player_position),5,Color.WHITE)
	draw_circle(map_point(player_position),2,Color("267de3"))
	draw_string(ThemeDB.fallback_font, Vector2(size.x*0.5-5,15), "N", HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color.WHITE)
	draw_rect(Rect2(Vector2.ZERO,size),Color("aab8ae"),false,1)
