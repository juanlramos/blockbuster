extends Camera2D

var target: Node2D

func _ready() -> void:
	target = get_parent().get_node_or_null("Player")
	make_current()
	_apply_background_limits()

func _process(delta: float) -> void:
	if target != null:
		global_position = global_position.lerp(target.global_position, delta * 3)

func _apply_background_limits() -> void:
	var background := get_parent().get_node_or_null("Background") as Sprite2D
	if background == null or background.texture == null:
		return

	var rect := background.get_rect()
	var corners: Array[Vector2] = [
		background.to_global(rect.position),
		background.to_global(Vector2(rect.end.x, rect.position.y)),
		background.to_global(rect.end),
		background.to_global(Vector2(rect.position.x, rect.end.y)),
	]
	var left: float = corners[0].x
	var top: float = corners[0].y
	var right: float = corners[0].x
	var bottom: float = corners[0].y
	for corner in corners:
		left = minf(left, corner.x)
		top = minf(top, corner.y)
		right = maxf(right, corner.x)
		bottom = maxf(bottom, corner.y)

	limit_left = ceili(left)
	limit_top = ceili(top)
	limit_right = floori(right)
	limit_bottom = floori(bottom)
