extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect

var _is_transitioning := false

func _ready() -> void:
	color_rect.modulate.a = 0.0
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

func transition_to(scene_path: String, duration: float = 1.0) -> void:
	# 連打や多重呼び出しを防ぐ
	if _is_transitioning:
		return
	_is_transitioning = true
	
	color_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	
	# 1. 暗転（フェードアウト）
	var fade_out := create_tween()
	fade_out.tween_property(color_rect, "modulate:a", 1.0, duration)
	await fade_out.finished
	
	# 2. シーン切り替え
	var err := get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("シーン遷移に失敗しました: %s" % scene_path)
		color_rect.modulate.a = 0.0
		color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_is_transitioning = false
		return
	
	# 3. 新しいシーンがツリーに入ったあとにフェードイン（明転）
	await get_tree().process_frame
	var fade_in := create_tween()
	fade_in.tween_property(color_rect, "modulate:a", 0.0, duration)
	await fade_in.finished
	
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_is_transitioning = false
