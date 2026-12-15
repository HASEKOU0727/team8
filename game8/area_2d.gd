extends Area2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	print("何かが接触しました:", body.name)

	if body.name == "CharacterBody2D":
		print("GOAL!")
