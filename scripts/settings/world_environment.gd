extends WorldEnvironment


@onready var canvas_layer: CanvasLayer = $"../CanvasLayer"


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("menu"):
		canvas_layer.visible = !canvas_layer.visible
	pass
func _on_h_slider_value_changed(value: float) -> void:
	environment.adjustment_saturation = value/100


func _on_h_slider_2_value_changed(value: float) -> void:
	environment.adjustment_brightness = value/100
