extends World
var mode=0;		#0=start, 1=exit

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
		
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_pressed("down"):
		if(mode==0):
			mode=1	#Exitに項目を変更する
			$"CanvasLayer/ka-soru".position = Vector2(615.0,361.0)
			
	if Input.is_action_pressed("up"):
		if(mode==1):
			mode=0	#Exitに項目を変更する
			$"CanvasLayer/ka-soru".position = Vector2(615.0,286.0)
			
	if Input.is_action_pressed("enter"):
		match mode:
			0:	#スタートボタン#
				Anten.fade_and_wait_enter("res://Stage_1.tscn")
				
			1:	#終わるボタン#
				get_tree().quit()
	pass
