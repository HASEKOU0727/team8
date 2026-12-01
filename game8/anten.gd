extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect

var _is_busy := false
var _waiting_for_confirm := false
var _next_scene_path := ""
var _fade_duration := 1.0

func _ready() -> void:
	color_rect.modulate.a = 0.0
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _unhandled_input(event: InputEvent) -> void:
	# 暗転完了後の入力待ち中だけエンターキーを受け付ける
	if not _waiting_for_confirm:
		return
	
	if event.is_action_pressed("ui_accept"):
		_waiting_for_confirm = false
		get_viewport().set_input_as_handled()
		_complete_transition()

## 指定した時間かけて暗転し、エンターキーが押されたら次シーンへ遷移する
func fade_and_wait_enter(scene_path: String, duration: float = 1.0) -> void:
	if _is_busy:
		return
	_is_busy = true
	_waiting_for_confirm = false
	_next_scene_path = scene_path
	_fade_duration = duration
	
	color_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	
	# 1. 暗転（フェードアウト）
	var fade_out := create_tween()
	fade_out.tween_property(color_rect, "modulate:a", 1.0, duration)
	await fade_out.finished
	
	# 2. 暗転完了後、エンターキーが押されるのを待つ
	_waiting_for_confirm = true

func _complete_transition() -> void:
	var err := get_tree().change_scene_to_file(_next_scene_path)
	if err != OK:
		push_error("シーン遷移に失敗しました: %s" % _next_scene_path)
		color_rect.modulate.a = 0.0
		color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_is_busy = false
		return
	
	# 3. 新しいシーンへ切り替わったらフェードインして通常状態に戻す
	await get_tree().process_frame
	var fade_in := create_tween()
	fade_in.tween_property(color_rect, "modulate:a", 0.0, _fade_duration)
	await fade_in.finished
	
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_is_busy = false
