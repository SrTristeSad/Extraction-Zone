extends Control
## Screen-space game feedback. Does not capture input.
var hit_time := 0.0
var hurt_time := 0.0
var kill_hit := false
var usable := true
var blocked := false
var shot_bloom := 0.0
var reload_progress := -1.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func reset() -> void:
	hit_time = 0.0
	hurt_time = 0.0
	kill_hit = false
	blocked = false
	shot_bloom = 0.0
	reload_progress = -1.0
	queue_redraw()

func hit(killed: bool) -> void:
	hit_time = 0.18
	kill_hit = killed

func shot(strength: float) -> void:
	shot_bloom = minf(8.0,shot_bloom+3.0*strength)

func hurt() -> void:
	hurt_time = 0.30

func _process(delta: float) -> void:
	if not visible:
		return
	hit_time = maxf(0.0,hit_time-delta)
	hurt_time = maxf(0.0,hurt_time-delta)
	shot_bloom = move_toward(shot_bloom,0.0,28.0*delta)
	queue_redraw()

func _draw() -> void:
	if hurt_time > 0.0:
		var color := Color(0.8,0.12,0.08,hurt_time/0.30*0.45)
		draw_rect(Rect2(Vector2.ZERO,Vector2(size.x,16)),color)
		draw_rect(Rect2(Vector2(0,size.y-16),Vector2(size.x,16)),color)
		draw_rect(Rect2(Vector2.ZERO,Vector2(16,size.y)),color)
		draw_rect(Rect2(Vector2(size.x-16,0),Vector2(16,size.y)),color)
	if not usable:
		return
	var p := get_local_mouse_position()
	if not Rect2(Vector2.ZERO,size).has_point(p):
		return
	var ink := Color("ffb470") if blocked else Color("f2f5eb")
	for axis in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
		draw_line(p+axis*(5.0+shot_bloom),p+axis*(12.0+shot_bloom),Color.BLACK,4.0,true)
		draw_line(p+axis*(5.0+shot_bloom),p+axis*(12.0+shot_bloom),ink,1.5,true)
	draw_circle(p,1.5,ink)
	if reload_progress >= 0.0:
		draw_arc(p,20.0,0.0,TAU,32,Color(0,0,0,0.65),3.0,true)
		draw_arc(p,20.0,-PI/2.0,-PI/2.0+TAU*reload_progress,32,Color("e9c974"),2.0,true)
	if hit_time > 0.0:
		var marker := Color("ffb65e") if kill_hit else Color.WHITE
		for axis in [Vector2(1,1),Vector2(-1,1),Vector2(1,-1),Vector2(-1,-1)]:
			draw_line(p+axis*4.0,p+axis*9.0,marker,2.0,true)
