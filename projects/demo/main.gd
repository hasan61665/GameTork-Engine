extends Node2D

const PLAYER_SPEED := 320.0
const PLAYER_RADIUS := 24.0
var player_position := Vector2(160, 270)
var target_position := Vector2(800, 270)
var won := false
var touch_direction := Vector2.ZERO

func _ready() -> void:
    get_viewport().size_changed.connect(queue_redraw)

func _process(delta: float) -> void:
    if won:
        return
    var direction := Vector2(
        Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
        Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
    ) + touch_direction
    if direction.length() > 1.0:
        direction = direction.normalized()
    player_position += direction * PLAYER_SPEED * delta
    var bounds := get_viewport_rect().size
    player_position.x = clampf(player_position.x, PLAYER_RADIUS, bounds.x - PLAYER_RADIUS)
    player_position.y = clampf(player_position.y, PLAYER_RADIUS, bounds.y - PLAYER_RADIUS)
    if player_position.distance_to(target_position) < PLAYER_RADIUS + 26.0:
        won = true
    queue_redraw()

func _draw() -> void:
    var bounds := get_viewport_rect().size
    draw_rect(Rect2(Vector2.ZERO, bounds), Color("#111827"))
    for x in range(0, int(bounds.x), 48):
        draw_line(Vector2(x, 0), Vector2(x, bounds.y), Color("#263449"), 1.0)
    for y in range(0, int(bounds.y), 48):
        draw_line(Vector2(0, y), Vector2(bounds.x, y), Color("#263449"), 1.0)
    draw_circle(target_position, 28.0, Color("#18c79a"))
    draw_circle(target_position, 15.0, Color("#b8ffe9"))
    draw_circle(player_position, PLAYER_RADIUS, Color("#8b5cf6"))
    draw_circle(player_position + Vector2(-7, -7), 7.0, Color("#e9d5ff"))
    draw_string(ThemeDB.fallback_font, Vector2(28, 42), "GAMETORK • GODOT ANDROID TEST", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
    draw_string(ThemeDB.fallback_font, Vector2(28, 72), "Move with arrows / WASD and reach the green target", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#b9c5d6"))
    if won:
        draw_rect(Rect2(Vector2.ZERO, bounds), Color(0, 0, 0, 0.55))
        draw_string(ThemeDB.fallback_font, bounds * 0.5 + Vector2(-100, 0), "LEVEL COMPLETE", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("#a7f3d0"))

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            touch_direction = (event.position - player_position).normalized()
        else:
            touch_direction = Vector2.ZERO
